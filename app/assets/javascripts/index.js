// app/assets/javascripts/index.js

(() => {
    // ---------------------------------------------------------
    // 1. 変数とステート管理
    // ---------------------------------------------------------
    let selectedIngredientsMap = new Map();
    let fridgeIngredients = [];
    const ALWAYS_HAVE_SEASONINGS = ['塩', 'こしょう', '醤油', 'みりん', '酒', '砂糖', 'サラダ油'];

    // ---------------------------------------------------------
    // 2. ヘルパー関数
    // ---------------------------------------------------------
    
    const getQuantityUnit = (name) => {
        const units = window.countableIngredientsWithUnits || {};
        return units[name] || { unit: '個', step: 1 };
    };

    const renderSelectedIngredients = () => {
        const list = document.getElementById('selected-ingredients-list');
        const form = document.getElementById('search-form');
        const checkbox = document.getElementById('use-fridge-ingredients');
        
        if (!list || !form) return;

        list.innerHTML = '';
        const ingredientsArray = Array.from(selectedIngredientsMap.entries());

        if (ingredientsArray.length === 0) {
            list.innerHTML = '<span class="text-gray-400 text-sm p-2">食材を選択してください。</span>';
        }

        form.querySelectorAll('input[name="ingredients[]"]').forEach(input => input.remove());

        ingredientsArray.forEach(([name, data]) => {
            if (ALWAYS_HAVE_SEASONINGS.includes(name) || data.quantity === 0) return;

            const isFromFridge = fridgeIngredients.includes(name) && checkbox && checkbox.checked;
            const bgClass = isFromFridge ? 'bg-blue-500 hover:bg-blue-600' : 'bg-[#d12255] hover:bg-[#a81b45]';
            
            const chip = document.createElement('div');
            chip.className = `selected-chip ${bgClass} text-white px-3 py-1 rounded-full flex items-center space-x-2 shadow-md mb-2 mr-2 transition duration-200`;
            chip.dataset.name = name;

            const nonCountables = window.nonCountableIngredients || [];
            const isNonCountable = nonCountables.includes(name);
            const displayQty = isNonCountable ? '' : `(${Math.round(data.quantity * 100) / 100}${data.unit})`;
            const iconHtml = isFromFridge ? `<svg class="w-4 h-4 mr-1 inline-block" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10"></path></svg>` : '';

            chip.innerHTML = `
                ${iconHtml}
                <span class="font-medium">${name} ${displayQty}</span>
                <button type="button" class="remove-chip-btn text-white opacity-80 hover:opacity-100 ml-2 leading-none focus:outline-none">
                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path></svg>
                </button>
            `;
            list.appendChild(chip);

            const input = document.createElement('input');
            input.type = 'hidden';
            input.name = 'ingredients[]';
            input.value = `${name}:${data.quantity}:${data.unit || ''}`;
            form.appendChild(input);
        });
        
        updateSearchButton();
    };

    const updateCardState = (name) => {
        const card = document.querySelector(`.ingredient-card[data-name="${name}"]`);
        if (!card) return;

        const checkbox = document.getElementById('use-fridge-ingredients');
        const hasData = selectedIngredientsMap.has(name) && selectedIngredientsMap.get(name).quantity > 0;

        if (hasData) {
            const isFromFridge = fridgeIngredients.includes(name) && checkbox && checkbox.checked;
            card.classList.remove('border-gray-200');
            card.classList.add('border-4', 'shadow-xl');
            
            if (isFromFridge) {
                card.classList.add('border-blue-500');
                card.classList.remove('border-[#d12255]');
            } else {
                card.classList.add('border-[#d12255]');
                card.classList.remove('border-blue-500');
            }
        } else {
            card.classList.remove('border-4', 'border-[#d12255]', 'border-blue-500', 'shadow-xl');
            card.classList.add('border-gray-200');
        }

        const display = card.querySelector('[data-quantity-display]');
        if (display) {
            const qty = hasData ? selectedIngredientsMap.get(name).quantity : 0;
            display.textContent = qty;
        }
    };

    const updateSearchButton = () => {
        const btn = document.querySelector('#search-form button[type="submit"]');
        const input = document.getElementById('recipe-search-input');
        if (!btn) return;

        const count = selectedIngredientsMap.size;
        const text = input ? input.value.trim() : "";

        if (count > 0) {
            btn.textContent = `この${count}種の食材でレシピを検索`;
        } else if (text.length > 0) {
            btn.textContent = `「${text}」でレシピを検索`;
        } else {
            btn.textContent = 'レシピを検索';
        }
    };

    const renderIngredientGrid = (category) => {
        const grid = document.getElementById('ingredient-grid');
        if (!grid) return;
        
        grid.innerHTML = '';
        const data = window.ingredientData || {};
        const items = data[category] || [];

        if (items.length === 0) {
            grid.innerHTML = `<div class="col-span-full text-center py-10 bg-gray-50 rounded-lg border border-dashed border-gray-300"><p class="text-gray-500">このカテゴリの食材はまだ登録されていません。</p></div>`;
            return;
        }

        items.forEach(item => {
            const name = item.name;
            if (ALWAYS_HAVE_SEASONINGS.includes(name)) return;

            const fallbackUrl = `https://placehold.co/100x100/FEECE8/F472B6?text=${name.substring(0,1)}`;
            const nonCountables = window.nonCountableIngredients || [];
            const isNonCountable = nonCountables.includes(name);
            const unitData = getQuantityUnit(name);

            const card = document.createElement('div');
            card.className = 'ingredient-card flex flex-col items-center p-3 bg-white rounded-xl shadow cursor-pointer transition duration-200 transform hover:scale-105 border-2 border-gray-200';
            card.dataset.name = name; // フィルタリング用にセット

            let controlHtml = '';
            if (!isNonCountable) {
                controlHtml = `
                    <div class="flex items-center space-x-2 mt-2 w-full justify-center">
                        <button type="button" data-action="decrement" class="quantity-btn bg-gray-200 text-gray-600 w-8 h-8 rounded-full flex items-center justify-center hover:bg-gray-300 transition shadow-sm font-bold">-</button>
                        <span class="text-sm font-bold text-[#d12255] min-w-[2rem] text-center" data-quantity-display>0</span>
                        <button type="button" data-action="increment" class="quantity-btn bg-gray-200 text-gray-600 w-8 h-8 rounded-full flex items-center justify-center hover:bg-gray-300 transition shadow-sm font-bold">+</button>
                    </div>
                    <span class="text-xs text-gray-500 mt-1">${unitData.unit}</span>`;
            } else {
                controlHtml = `<span class="text-xs text-gray-400 mt-3 h-[32px] flex items-center justify-center">選択</span>`;
            }

            card.innerHTML = `
                <div class="relative w-16 h-16 mb-2">
                    <img src="${item.image}" alt="${name}" 
                         class="w-full h-full object-cover rounded-full shadow-sm" 
                         onerror="this.onerror=null;this.src='${fallbackUrl}';">
                </div>
                <span class="text-sm font-bold text-gray-700 text-center leading-tight min-h-[2.5rem] flex items-center justify-center">${name}</span>
                ${controlHtml}
            `;
            grid.appendChild(card);
            updateCardState(name);
        });
        
        // グリッド描画後にフィルターを再適用する
        filterIngredients();
    };

    const toggleFridge = (isChecked) => {
        fridgeIngredients.forEach(name => {
            if (ALWAYS_HAVE_SEASONINGS.includes(name)) return;
            const nonCountables = window.nonCountableIngredients || [];
            const isNonCountable = nonCountables.includes(name);
            const unitData = getQuantityUnit(name);

            if (isChecked) {
                if (!selectedIngredientsMap.has(name) || selectedIngredientsMap.get(name).quantity === 0) {
                    selectedIngredientsMap.set(name, { quantity: 1, unit: !isNonCountable ? unitData.unit : '' });
                }
            } else {
                if (fridgeIngredients.includes(name)) {
                    selectedIngredientsMap.delete(name);
                }
            }
            updateCardState(name);
        });
        renderSelectedIngredients();
    };

    // ★追加: 食材フィルター機能
    const filterIngredients = () => {
        const filterInput = document.getElementById('ingredient-filter-input');
        if (!filterInput) return;
        
        const term = filterInput.value.toLowerCase().trim();
        const cards = document.querySelectorAll('.ingredient-card');
        
        cards.forEach(card => {
            const name = card.dataset.name.toLowerCase();
            // 名前が一致するかチェック
            if (name.includes(term)) {
                card.style.display = ''; // 表示
            } else {
                card.style.display = 'none'; // 非表示
            }
        });
    };

    // ★追加: 音声入力機能
    const startVoiceRecognition = () => {
        // ブラウザの互換性チェック
        const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
        if (!SpeechRecognition) {
            alert("お使いのブラウザは音声入力に対応していません。Google Chromeなどの対応ブラウザをご利用ください。");
            return;
        }

        const recognition = new SpeechRecognition();
        recognition.lang = 'ja-JP'; // 日本語
        recognition.interimResults = false; // 確定した結果のみ取得

        const voiceBtn = document.getElementById('voice-search-btn');
        if (voiceBtn) {
            voiceBtn.classList.add('text-[#d12255]', 'bg-red-50', 'animate-pulse'); // 録音中の見た目
        }

        recognition.onresult = (event) => {
            const transcript = event.results[0][0].transcript;
            const filterInput = document.getElementById('ingredient-filter-input');
            if (filterInput) {
                filterInput.value = transcript; // 結果を入力欄に入れる
                filterIngredients(); // フィルタリング実行
            }
        };

        recognition.onend = () => {
            if (voiceBtn) {
                voiceBtn.classList.remove('text-[#d12255]', 'bg-red-50', 'animate-pulse');
            }
        };

        recognition.onerror = (event) => {
            console.error("音声認識エラー:", event.error);
            if (voiceBtn) {
                voiceBtn.classList.remove('text-[#d12255]', 'bg-red-50', 'animate-pulse');
            }
        };

        recognition.start();
    };

    // ---------------------------------------------------------
    // 4. イベント委譲
    // ---------------------------------------------------------
    
    if (!window.recipeAppEventsBound) {
        
        document.addEventListener('click', (e) => {
            // A. タブ切り替え
            if (e.target.closest('.tab-btn')) {
                const btn = e.target.closest('.tab-btn');
                document.querySelectorAll('.tab-btn').forEach(b => {
                    b.classList.remove('active-tab', 'border-[#d12255]', 'text-[#d12255]', 'font-bold');
                    b.classList.add('border-transparent', 'text-gray-600');
                });
                btn.classList.remove('border-transparent', 'text-gray-600');
                btn.classList.add('active-tab', 'border-[#d12255]', 'text-[#d12255]', 'font-bold');
                
                // タブを切り替えたらフィルター入力はクリアするのが一般的だが、
                // 続けて検索したい場合もあるため維持する。
                renderIngredientGrid(btn.dataset.category);
            }

            // B. 食材カード操作
            if (e.target.closest('.ingredient-card')) {
                const card = e.target.closest('.ingredient-card');
                const btn = e.target.closest('.quantity-btn');
                const name = card.dataset.name;
                
                const nonCountables = window.nonCountableIngredients || [];
                const isNonCountable = nonCountables.includes(name);
                const unitData = getQuantityUnit(name);
                let currentQty = selectedIngredientsMap.has(name) ? selectedIngredientsMap.get(name).quantity : 0;

                if (btn && !isNonCountable) {
                    const action = btn.dataset.action;
                    if (action === 'increment') {
                        currentQty = currentQty === 0 ? unitData.step : currentQty + unitData.step;
                    } else if (action === 'decrement' && currentQty > unitData.step) {
                        currentQty = currentQty - unitData.step;
                    } else {
                        currentQty = 0;
                    }
                    currentQty = Math.round(currentQty * 100) / 100;
                } else if (!btn) {
                    if (!isNonCountable) {
                        currentQty = (currentQty === 0) ? unitData.step : 0;
                    } else {
                        currentQty = (currentQty === 0) ? 1 : 0;
                    }
                }

                if (currentQty > 0) {
                    selectedIngredientsMap.set(name, { quantity: currentQty, unit: !isNonCountable ? unitData.unit : '' });
                } else {
                    selectedIngredientsMap.delete(name);
                }
                
                updateCardState(name);
                renderSelectedIngredients();
            }

            // C. 削除ボタン
            if (e.target.closest('.remove-chip-btn')) {
                const chip = e.target.closest('.selected-chip');
                const name = chip.dataset.name;
                selectedIngredientsMap.delete(name);
                renderSelectedIngredients();
                updateCardState(name);
            }

            // D. 冷蔵庫チェックボックス
            if (e.target.id === 'use-fridge-ingredients') {
                toggleFridge(e.target.checked);
            }

            // E. ★追加: 音声入力ボタン
            if (e.target.closest('#voice-search-btn')) {
                startVoiceRecognition();
            }
        });

        // 入力イベント
        document.addEventListener('input', (e) => {
            // レシピ検索窓
            if (e.target.id === 'recipe-search-input') {
                updateSearchButton();
            }
            // ★追加: 食材フィルター
            if (e.target.id === 'ingredient-filter-input') {
                filterIngredients();
            }
        });

        // サブミットイベント
        document.addEventListener('submit', (e) => {
            if (e.target.id === 'search-form') {
                const input = document.getElementById('recipe-search-input');
                const text = input ? input.value.trim() : "";
                const count = selectedIngredientsMap.size;
                const checkbox = document.getElementById('use-fridge-ingredients');
                
                if (count === 0 && text === "") {
                    e.preventDefault();
                    if (checkbox && checkbox.checked && fridgeIngredients.length === 0) {
                        alert('冷蔵庫に食材が登録されていません。');
                    } else {
                        alert('検索する食材を選択するか、レシピ名を入力してください。');
                    }
                }
            }
        });

        window.recipeAppEventsBound = true;
    }

    // ---------------------------------------------------------
    // 5. セットアップ関数
    // ---------------------------------------------------------
    window.setupRecipeIndex = () => {
        const searchForm = document.getElementById('search-form');
        if (!searchForm) return;

        selectedIngredientsMap.clear();
        
        const fData = searchForm.dataset.fridgeIngredients;
        if (fData) {
            try { fridgeIngredients = JSON.parse(fData); } catch(e) { fridgeIngredients = []; }
        }

        // タブ初期表示
        const tabs = document.querySelectorAll('.tab-btn');
        if (tabs.length > 0) {
            let activeTab = document.querySelector('.tab-btn.active-tab') || tabs[0];
            activeTab.classList.remove('border-transparent', 'text-gray-600');
            activeTab.classList.add('active-tab', 'border-[#d12255]', 'text-[#d12255]', 'font-bold');
            renderIngredientGrid(activeTab.dataset.category);
        }

        const checkbox = document.getElementById('use-fridge-ingredients');
        if (checkbox && checkbox.checked) {
            toggleFridge(true);
        } else {
            renderSelectedIngredients();
        }

        // フィルター入力欄のクリア
        const filterInput = document.getElementById('ingredient-filter-input');
        if(filterInput) filterInput.value = '';

        updateSearchButton();
    };

    // ---------------------------------------------------------
    // 6. 実行トリガー
    // ---------------------------------------------------------
    
    document.addEventListener('turbo:load', window.setupRecipeIndex);
    
    window.addEventListener('popstate', () => {
        setTimeout(window.setupRecipeIndex, 50);
    });

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', window.setupRecipeIndex);
    } else {
        window.setupRecipeIndex();
    }

})();