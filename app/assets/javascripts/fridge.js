// 注意: ingredients.js がグローバル変数 (window.ingredientData など) を定義している前提です。

document.addEventListener('DOMContentLoaded', () => {
    const csrfToken = document.querySelector('meta[name="csrf-token"]').content;

    // グローバル変数としてアクセスする (windowオブジェクトから取得)
    const countableIngredientsWithUnits = window.countableIngredientsWithUnits || {};
    const nonCountableIngredients = window.nonCountableIngredients || [];
    const ingredientData = window.ingredientData || {};

    // UI elements for the new input method
    const fridgeTabButtons = document.querySelectorAll('.fridge-tab-btn');
    const fridgeIngredientGrid = document.getElementById('fridge-ingredient-grid');
    const fridgeSearchInput = document.getElementById('fridge-search-input');
    const fridgeSuggestionList = document.getElementById('fridge-suggestion-list');
    const fridgeSelectedIngredientsList = document.getElementById('fridge-selected-ingredients-list');
    const fridgeSelectedEmptyState = document.getElementById('fridge-selected-empty-state');
    const addToFridgeBtn = document.getElementById('add-to-fridge-btn');

    // UI elements for the stored items
    const fridgeListItems = document.getElementById('fridge-list-items');
    const fridgeEmptyState = document.getElementById('fridge-empty-state');

    // Map to hold newly selected ingredients (Name -> {quantity, unit})
    const selectedIngredientsMap = new Map();

    const getIngredientDetails = (name) => {
        return Object.values(ingredientData).flat().find(item => item.name === name);
    };

    const getQuantityUnit = (name) => {
        return countableIngredientsWithUnits[name] || { unit: '個', step: 1 };
    };

    const isNonCountable = (name) => nonCountableIngredients.includes(name);

    // --- Core Logic for Stored Fridge Items (省略) ---
    const fetchFridgeItems = async () => {
        try {
            const response = await fetch('/fridge');
            if (!response.ok) throw new Error('冷蔵庫アイテムの取得に失敗しました。');
            const html = await response.text();
            
            const matchResult = html.match(/<ul id="fridge-list-items"([\s\S]*?)<\/ul>/i);
            
            if (matchResult && matchResult[0]) {
                const tempDiv = document.createElement('div');
                tempDiv.innerHTML = matchResult[0];
                const newFridgeList = tempDiv.querySelector('#fridge-list-items');
            
                if (newFridgeList) {
                    fridgeListItems.innerHTML = newFridgeList.innerHTML;
                }
            }

            const items = fridgeListItems.querySelectorAll('li');
            const emptyStateElement = document.getElementById('fridge-empty-state');
            if (emptyStateElement) {
                if (items.length === 0) {
                    emptyStateElement.classList.remove('hidden');
                } else {
                    emptyStateElement.classList.add('hidden');
                }
            }
        } catch (error) {
            console.error('冷蔵庫アイテムの取得エラー:', error);
        }
    };


    // --- Core Logic for New Ingredient Selection ---

    const updateCardState = (name) => {
        // 選択されたMapに存在するかどうかで、ハイライトの有無を決定
        const card = document.querySelector(`.ingredient-card[data-name="${name}"]`);
        if (card) {
            if (selectedIngredientsMap.has(name)) {
                card.classList.add('border-4', 'border-[#d12255]', 'shadow-xl');
            } else {
                card.classList.remove('border-4', 'border-[#d12255]', 'shadow-xl');
            }
        }
    };

    const renderSelectedIngredients = () => {
        fridgeSelectedIngredientsList.innerHTML = '';
        
        if (selectedIngredientsMap.size === 0) {
            fridgeSelectedEmptyState.classList.remove('hidden');
            fridgeSelectedIngredientsList.appendChild(fridgeSelectedEmptyState);
            return;
        }

        fridgeSelectedEmptyState.classList.add('hidden');

        selectedIngredientsMap.forEach((details, name) => {
            if (name === '水') return; 

            const chip = document.createElement('div');
            chip.classList.add('selected-chip', 'bg-[#d12255]', 'text-white', 'px-3', 'py-1', 'rounded-full', 'flex', 'items-center', 'space-x-2', 'shadow-md', 'mb-2', 'mr-2', 'transition', 'duration-200');
            chip.setAttribute('data-name', name);

            const displayQty = isNonCountable(name) ? '' : `(${Math.round(details.quantity * 100) / 100}${details.unit})`;
            
            chip.innerHTML = `
                <span>${name} ${displayQty}</span>
                <button type="button" class="remove-chip-btn text-white hover:text-gray-200 ml-1 leading-none">
                    <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg>
                </button>
            `;
            fridgeSelectedIngredientsList.appendChild(chip);
        });
    };

    const renderIngredientCards = (category) => {
        fridgeIngredientGrid.innerHTML = '';
        
        if (!ingredientData || !ingredientData[category]) {
            fridgeIngredientGrid.innerHTML = `<div class="col-span-full text-center text-gray-500 py-8">食材データが見つかりません。</div>`;
            return;
        }

        const ingredientsToRender = ingredientData[category];

        ingredientsToRender.forEach(item => {
            const name = item.name;
            const unitData = getQuantityUnit(name);
            const isCountable = !isNonCountable(name);

            const card = document.createElement('div');
            card.className = `ingredient-card flex flex-col items-center p-3 bg-white rounded-xl shadow-lg cursor-pointer transition duration-300 transform hover:scale-105 ${selectedIngredientsMap.has(name) ? 'border-4 border-[#d12255] shadow-xl' : ''}`;
            card.setAttribute('data-name', name);
            
            // 未選択の場合は数量表示を 0 にする
            const currentQty = selectedIngredientsMap.has(name) ? 
                                Math.round(selectedIngredientsMap.get(name).quantity * 100) / 100 : 
                                0; // 0を表示

            let quantityControl = '';
            if (isCountable) {
                quantityControl = `
                    <div class="flex items-center space-x-1 mt-1">
                        <button type="button" data-action="decrement" class="quantity-btn bg-gray-200 text-gray-700 px-2 py-1 rounded-full text-xs font-bold hover:bg-gray-300 transition">-</button>
                        <span class="text-sm font-bold text-[#d12255] w-8 text-center" data-quantity-display>
                            ${currentQty}
                        </span>
                        <button type="button" data-action="increment" class="quantity-btn bg-gray-200 text-gray-700 px-2 py-1 rounded-full text-xs font-bold hover:bg-gray-300 transition">+</button>
                    </div>
                    <span class="text-xs text-gray-500 mt-1">${unitData.unit}</span>
                `;
            } else {
                quantityControl = `<span class="text-xs text-gray-500 mt-1 h-[40px] flex items-center justify-center">調味料</span>`; 
            }

            card.innerHTML = `
                <img src="${item.image}" alt="${name}" class="w-12 h-12 rounded-full object-cover mb-2">
                <span class="text-sm font-semibold text-gray-800 text-center mb-2">${name}</span>
                ${quantityControl}
            `;
            fridgeIngredientGrid.appendChild(card);
        });
    };

    // --- Event Listeners ---

    // 1. タブボタンのイベントリスナー (省略)
    fridgeTabButtons.forEach((button) => {
        button.addEventListener('click', () => {
            fridgeTabButtons.forEach(btn => btn.classList.remove('active-tab', 'border-[#d12255]', 'text-[#d12255]', 'font-bold'));
            button.classList.add('active-tab', 'border-[#d12255]', 'text-[#d12255]', 'font-bold');
            const category = button.getAttribute('data-category');
            renderIngredientCards(category);
        });
    });

    // 2. カード/数量ボタンのイベントリスナー (イベント委譲)
    fridgeIngredientGrid.addEventListener('click', (e) => {
        const card = e.target.closest('.ingredient-card');
        const btn = e.target.closest('.quantity-btn');

        if (!card) return;

        const name = card.getAttribute('data-name');
        const unitData = getQuantityUnit(name);
        const step = unitData.step;
        const isCountableItem = !isNonCountable(name);
        
        let currentQty = selectedIngredientsMap.has(name) ? selectedIngredientsMap.get(name).quantity : 0; // 未選択なら0からスタート

        if (btn && isCountableItem) {
            // 数量ボタンのクリック処理 (数える食材のみ)
            const action = btn.getAttribute('data-action');
            if (action === 'increment') {
                currentQty = currentQty === 0 ? step : currentQty + step;
                currentQty = Math.round(currentQty * 100) / 100;
            } else if (action === 'decrement' && currentQty > step) {
                currentQty = currentQty - step;
                currentQty = Math.round(currentQty * 100) / 100;
            } else if (action === 'decrement' && currentQty <= step) {
                 // 数量がステップ値以下になったら削除 -> 選択状態も解除される
                selectedIngredientsMap.delete(name);
                updateCardState(name); // ハイライトを解除
                renderSelectedIngredients();
                card.querySelector('[data-quantity-display]').textContent = 0; 
                return;
            }

            selectedIngredientsMap.set(name, { quantity: currentQty, unit: unitData.unit });
            card.querySelector('[data-quantity-display]').textContent = currentQty;

        } else if (!btn) {
            // カード本体のクリック処理 (トグル選択)
            if (selectedIngredientsMap.has(name)) {
                // 選択済みの場合 -> 削除
                selectedIngredientsMap.delete(name);
                if (isCountableItem) {
                    // 削除時、数量を 0 に戻す
                    card.querySelector('[data-quantity-display]').textContent = 0; 
                }
            } else {
                // 新規選択時 -> デフォルト数量で追加し、表示も更新
                const initialQty = isCountableItem ? step : 1;
                const initialUnit = isCountableItem ? unitData.unit : '';
                
                selectedIngredientsMap.set(name, { quantity: initialQty, unit: initialUnit });
                
                if (isCountableItem) {
                    // 新規選択時はstep値を表示
                    card.querySelector('[data-quantity-display]').textContent = step; 
                }
            }
        }
        
        updateCardState(name); // selectedIngredientsMapの状態に基づいてハイライトを更新
        renderSelectedIngredients();
    });

    // 3. 選択されたチップの削除ボタンイベント (省略)
    fridgeSelectedIngredientsList.addEventListener('click', (e) => {
        if (e.target.closest('.remove-chip-btn')) {
            const chip = e.target.closest('.selected-chip');
            const ingredientName = chip.getAttribute('data-name');
            
            selectedIngredientsMap.delete(ingredientName);
            renderSelectedIngredients();
            updateCardState(ingredientName); // ハイライト解除
            
            // 数量を 0 に戻す
            const card = document.querySelector(`.ingredient-card[data-name="${ingredientName}"]`);
            if (card) {
                const display = card.querySelector('[data-quantity-display]');
                if (display) display.textContent = 0;
            }

            const activeTab = document.querySelector('.fridge-tab-btn.active-tab');
            if (activeTab) {
                renderIngredientCards(activeTab.getAttribute('data-category'));
            }
        }
    });

    // 4. テキスト入力のパースと追加ロジック (省略)
    const parseInput = (input) => {
        const match = input.trim().match(/^(.+?)\s*(\d+(\.\d+)?)\s*([a-zA-Zあ-んア-ン一-龠]+)$/);
        
        if (match) {
            const name = match[1].trim();
            const quantity = parseFloat(match[2]);
            const unit = match[4].trim();

            if (getIngredientDetails(name) && quantity > 0) {
                return { name, quantity, unit };
            }
        }
        
        const name = input.trim();
        const details = getQuantityUnit(name);
        if (getIngredientDetails(name)) {
             const initialQty = isNonCountable(name) ? 1 : details.step;
             const initialUnit = isNonCountable(name) ? '' : details.unit;
             return { name, quantity: initialQty, unit: initialUnit };
        }

        return null;
    };

    fridgeSearchInput.addEventListener('keydown', (e) => {
        if (e.key === 'Enter') {
            e.preventDefault();
            const input = fridgeSearchInput.value.trim();
            const parsed = parseInput(input);
            
            if (parsed) {
                selectedIngredientsMap.set(parsed.name, { quantity: parsed.quantity, unit: parsed.unit });
                renderSelectedIngredients();
                updateCardState(parsed.name);
                
                // 数量を表示に反映させる
                const card = document.querySelector(`.ingredient-card[data-name="${parsed.name}"]`);
                if (card) {
                    const display = card.querySelector('[data-quantity-display]');
                    if (display) display.textContent = Math.round(parsed.quantity * 100) / 100;
                }

                fridgeSearchInput.value = '';
            } else {
                alert('「食材名 数量 単位」の形式で正しく入力してください（例: 鶏もも肉 250g または 塩）');
            }
            fridgeSuggestionList.classList.add('hidden');
        }
    });


    // 5. 冷蔵庫への追加実行ボタン
    addToFridgeBtn.addEventListener('click', async () => {
        if (selectedIngredientsMap.size === 0) {
            alert('追加する食材を選択または入力してください。');
            return;
        }

        const promises = [];
        let hasFailed = false;

        selectedIngredientsMap.forEach((details, name) => {
            const promise = fetch('/fridge_ingredients', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'X-CSRF-Token': csrfToken
                },
                body: JSON.stringify({
                    fridge_ingredient: {
                        ingredient_name: name,
                        quantity: details.quantity,
                        unit: details.unit
                    }
                })
            })
            // サーバーからの応答が成功したか確認する処理を追加
            .then(response => {
                if (!response.ok) {
                    // 200-299以外のステータスコードの場合、エラーを投げる
                    throw new Error(`Failed to save ${name}. Server returned status: ${response.status}`);
                }
                return response;
            })
            .catch(error => {
                console.error(`食材 ${name} の登録に失敗しました。`, error);
                hasFailed = true;
                // catchでエラーを再 throw しないと Promise.all が成功と見なしてしまうため、処理を中断
                throw error;
            });
            promises.push(promise);
        });

        try {
            await Promise.all(promises);
            
            if (hasFailed) {
                 // Promise.allを通過したとしても、個別の処理でhasFailedがtrueになっていれば、ここで通知（通常はPromise.allがrejectするので不要だが念のため）
                 alert('一部の食材の追加に失敗しました。コンソールを確認してください。');
                 return;
            }

            alert('食材を冷蔵庫に追加しました。');
            
            // 成功後、選択状態を解除し、カードの数量を 0 に戻す
            selectedIngredientsMap.forEach((_, name) => {
                const card = document.querySelector(`.ingredient-card[data-name="${name}"]`);
                if (card) {
                     const display = card.querySelector('[data-quantity-display]');
                     if (display) display.textContent = 0; // 数量表示を 0 に
                }
            });
            
            selectedIngredientsMap.clear();
            renderSelectedIngredients();
            
            const activeTab = document.querySelector('.fridge-tab-btn.active-tab');
            if (activeTab) {
                renderIngredientCards(activeTab.getAttribute('data-category')); // ハイライト解除のため再レンダリング
            }
            
            // 成功した場合は、リストを更新
            await fetchFridgeItems();
            
        } catch (error) {
            console.error('冷蔵庫への食材追加の全体処理でエラーが発生しました:', error);
            alert('食材の追加処理中に予期せぬエラーが発生しました。コンソールを確認してください。');
        }
    });

    // 6. 冷蔵庫アイテムの削除ロジック (省略)
    fridgeListItems.addEventListener('click', async (e) => {
        const btn = e.target.closest('.remove-fridge-item-btn');
        if (btn && confirm('この食材を冷蔵庫から削除しますか？')) {
            const itemId = btn.dataset.id;
            try {
                const response = await fetch(`/fridge_ingredients/${itemId}`, {
                    method: 'DELETE',
                    headers: {
                        'X-CSRF-Token': csrfToken
                    }
                });
                
                if (!response.ok) throw new Error('冷蔵庫アイテム削除に失敗しました。');
                
                await fetchFridgeItems();
            } catch (error) {
                console.error('冷蔵庫アイテム削除エラー:', error);
                alert('食材の削除に失敗しました。');
            }
        }
    });
    
    // 7. 初期表示 (省略)
    if (fridgeTabButtons.length > 0) {
        const initialButton = fridgeTabButtons[0];
        if (!initialButton.classList.contains('active-tab')) {
            initialButton.classList.add('active-tab', 'border-[#d12255]', 'text-[#d12255]', 'font-bold');
        }
        renderIngredientCards(initialButton.getAttribute('data-category'));
    }
    
    // 8. 初期ロード時に冷蔵庫のアイテムを取得 (省略)
    fetchFridgeItems();
});