export function getShop() {
    return {
        name: process.env.SHOP_NAME || 'Shivam Electricals',
        address: process.env.SHOP_ADDRESS || '',
        phone: process.env.SHOP_PHONE || '',
        billTitle: process.env.BILL_TITLE || 'Bill',
        billPrefix: process.env.BILL_PREFIX || 'SE'
    };
}