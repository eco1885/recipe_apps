// 単位（グラムやcc）の概念がある食材と、そのデフォルトの単位とステップ
window.countableIngredientsWithUnits = {
    '豚バラ肉': { name: '豚バラ肉', unit: 'g', step: 50 },
    '鶏もも肉': { name: '鶏もも肉', unit: 'g', step: 50 },
    '牛肉': { name: '牛肉', unit: 'g', step: 50 },
    '鮭': { name: '鮭', unit: '切', step: 1 },
    'アジ': { name: 'アジ', unit: '尾', step: 1 },
    'エビ': { name: 'エビ', unit: '尾', step: 1 },
    '牛乳': { name: '牛乳', unit: 'cc', step: 100 },
    'チーズ': { name: 'チーズ', unit: 'g', step: 10 },
    'バター': { name: 'バター', unit: 'g', step: 10 },
    'たまねぎ': { name: 'たまねぎ', unit: '個', step: 1 },
    'にんじん': { name: 'にんじん', unit: '本', step: 1 },
    'じゃがいも': { name: 'じゃがいも', unit: '個', step: 1 },
    'キャベツ': { name: 'キャベツ', unit: '個', step: 0.25 },
    '豆腐': { name: '豆腐', unit: '丁', step: 1 },
    'りんご': { name: 'りんご', unit: '個', step: 1 },
    'バナナ': { name: 'バナナ', unit: '本', step: 1 },
    'いちご': { name: 'いちご', unit: '粒', step: 1 },
    'オレンジ': { name: 'オレンジ', unit: '個', step: 1 },
    '卵': { name: '卵', unit: '個', step: 1 },
    'トマト缶': { name: 'トマト缶', unit: '個', step: 1 },
    'カレールー': { name: 'カレールー', unit: '個', step: 1 }
};

// 数量の概念がない食材のリスト（調味料など）
window.nonCountableIngredients = [
    '醤油', '味噌', 'ごま油', '塩', '砂糖', 'みりん', '酒',
    'シナモン', 'クミン', 'パプリカパウダー', 'ブラックペッパー', 'ローリエ'
];

// 画像のプレースホルダーと単位のある食材のデータ
window.ingredientData = {
    '野菜': [
        { name: 'たまねぎ', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=たまねぎ' },
        { name: 'にんじん', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=にんじん' },
        { name: 'じゃがいも', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=じゃがいも' },
        { name: 'キャベツ', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=キャベツ' },
        { name: '豆腐', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=豆腐' },
    ],
    '肉': [
        { name: '豚バラ肉', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=豚バラ肉' },
        { name: '鶏もも肉', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=鶏もも肉' },
        { name: '牛肉', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=牛肉' },
    ],
    '魚介': [
        { name: '鮭', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=鮭' },
        { name: 'アジ', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=アジ' },
        { name: 'エビ', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=エビ' },
    ],
    '果物': [
        { name: 'りんご', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=りんご' },
        { name: 'バナナ', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=バナナ' },
        { name: 'いちご', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=いちご' },
        { name: 'オレンジ', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=オレンジ' },
    ],
    '乳製品': [
        { name: '牛乳', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=牛乳' },
        { name: 'チーズ', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=チーズ' },
        { name: 'バター', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=バター' },
    ],
    '調味料': [
        { name: '味噌', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=味噌' },
        { name: 'シナモン', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=シナモン' },
        { name: 'クミン', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=クミン' },
        { name: 'パプリカパウダー', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=パプリカパウダー' },
        { name: 'ブラックペッパー', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=ブラックペッパー' },
        { name: 'ローリエ', image: 'https://placehold.co/100x100/FEECE8/F472B6?text=ローリエ' },
    ]
};