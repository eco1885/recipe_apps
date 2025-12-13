// app/assets/javascripts/shopping_list.js

document.addEventListener('DOMContentLoaded', () => {
    const addToShoppingListBtn = document.getElementById('add-to-shopping-list-btn');
    const shoppingListItemsContainer = document.getElementById('shopping-list-items');
    const emptyState = document.getElementById('shopping-list-empty-state');
    const csrfToken = document.querySelector('meta[name="csrf-token"]').content;

    let shoppingListId = null;

    // 買い物リストのIDを取得し、アイテムをレンダリングする
    const initializeShoppingList = async () => {
        try {
            // 買い物リストのIDを取得または作成
            const response = await fetch('/shopping_lists', { 
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'X-CSRF-Token': csrfToken
                }
            });
            if (!response.ok) {
                console.error('APIレスポンスエラー:', response.status, response.statusText);
                throw new Error('買い物リストの作成/取得に失敗しました。');
            }
            const data = await response.json();
            shoppingListId = data.shopping_list_id;

            // 買い物リストアイテムを取得
            const itemsResponse = await fetch(`/shopping_lists/${shoppingListId}`);
            if (!itemsResponse.ok) throw new Error('買い物リストアイテムの取得に失敗しました。');
            const items = await itemsResponse.json();

            renderShoppingList(items);

        } catch (error) {
            console.error('初期化エラー:', error);
        }
    };

    // 買い物メモのUIをレンダリング
    const renderShoppingList = (items) => {
        shoppingListItemsContainer.innerHTML = '';
        if (items.length === 0) {
            emptyState.classList.remove('hidden');
        } else {
            emptyState.classList.add('hidden');
            items.forEach((item) => {
                const li = document.createElement('li');
                li.classList.add('flex', 'items-center', 'py-2', 'border-b', 'border-gray-200', 'last:border-b-0');
                
                const isCheckedClass = item.is_checked ? 'line-through text-gray-500' : 'text-gray-800';

                li.innerHTML = `
                    <input type="checkbox" data-id="${item.id}" ${item.is_checked ? 'checked' : ''} class="mr-3 h-5 w-5 text-[#d12255] border-gray-300 rounded focus:ring-[#d12255]">
                    <span class="flex-grow ${isCheckedClass}">${item.ingredient_name} (${item.quantity} ${item.unit})</span>
                    <button data-id="${item.id}" class="remove-item-btn text-gray-400 hover:text-red-500 ml-2">
                        <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                        </svg>
                    </button>
                `;
                shoppingListItemsContainer.appendChild(li);
            });
        }
    };

    // 「買い物メモに追加」ボタンのイベント
    addToShoppingListBtn.addEventListener('click', async () => {
        if (!shoppingListId) {
            console.error("買い物リストIDが利用できません。");
            return;
        }

        for (const item of missingIngredientsData) {
            try {
                const response = await fetch(`/shopping_lists/${shoppingListId}/shopping_list_items`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                        'X-CSRF-Token': csrfToken
                    },
                    body: JSON.stringify({ shopping_list_item: item })
                });
                if (!response.ok) throw new Error('食材の追加に失敗しました。');
            } catch (error) {
                console.error('食材の追加エラー:', error);
            }
        }
        
        initializeShoppingList();
    });

    // チェックボックスのイベント
    shoppingListItemsContainer.addEventListener('change', async (e) => {
        if (e.target.type === 'checkbox') {
            const itemId = e.target.dataset.id;
            const isChecked = e.target.checked;
            try {
                await fetch(`/shopping_list_items/${itemId}`, {
                    method: 'PATCH',
                    headers: {
                        'Content-Type': 'application/json',
                        'X-CSRF-Token': csrfToken
                    },
                    body: JSON.stringify({ is_checked: isChecked })
                });
                initializeShoppingList();
            } catch (error) {
                console.error('チェックボックスの更新エラー:', error);
            }
        }
    });

    // 削除ボタンのイベント
    shoppingListItemsContainer.addEventListener('click', async (e) => {
        const btn = e.target.closest('.remove-item-btn');
        if (btn) {
            const itemId = btn.dataset.id;
            try {
                await fetch(`/shopping_list_items/${itemId}`, {
                    method: 'DELETE',
                    headers: {
                        'X-CSRF-Token': csrfToken
                    }
                });
                initializeShoppingList();
            } catch (error) {
                console.error('アイテム削除エラー:', error);
            }
        }
    });

    // ページ読み込み時に買い物メモを初期化
    initializeShoppingList();
});