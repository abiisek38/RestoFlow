export type BusinessType = 'restaurant' | 'cafe' | 'tea_shop' | 'bakery' | 'fast_food' | 'hotel_dining' | 'other';
export type Product = { id: string; name: string; category: string; price: number; available: boolean; sku?: string };
export type OrderItem = { productId: string; name: string; price: number; quantity: number };
export type Order = { id: string; number: number; createdAt: string; items: OrderItem[]; subtotal: number; discount: number; total: number; payment: 'Cash' | 'QR / Digital' | 'Card' | 'Unpaid'; status: 'Completed' | 'Preparing' | 'Ready' | 'Cancelled'; table?: string };
export type Expense = { id: string; title: string; category: string; amount: number; date: string };
export type Customer = { id: string; name: string; phone: string; notes?: string };
export type TableInfo = { id: string; name: string; seats: number; status: 'Available' | 'Occupied' };
export type Workspace = { name: string; type: BusinessType; branch: string; language: 'en' | 'ne'; currency: string; taxRate: number; serviceCharge: number; address: string; phone: string; logoText: string };
export type AppData = { workspace: Workspace | null; products: Product[]; orders: Order[]; expenses: Expense[]; customers: Customer[]; tables: TableInfo[]; inventory: {id:string;name:string;unit:string;quantity:number;minimum:number}[]; staff: {id:string;name:string;role:string;status:string}[]; settings: {theme:'light'|'dark'; receiptFooter:string; modules: Record<string,boolean>}; nextOrderNumber: number };

const KEY = 'restoflow.prototype.v1';
export const defaultData: AppData = {
  workspace: null,
  products: [
    {id:'p1',name:'Chicken Momo',category:'Momo',price:180,available:true},
    {id:'p2',name:'Veg Momo',category:'Momo',price:140,available:true},
    {id:'p3',name:'Chicken Chowmein',category:'Noodles',price:160,available:true},
    {id:'p4',name:'Veg Chowmein',category:'Noodles',price:130,available:true},
    {id:'p5',name:'Milk Tea',category:'Drinks',price:35,available:true},
    {id:'p6',name:'Black Tea',category:'Drinks',price:25,available:true},
    {id:'p7',name:'Veg Khaja Set',category:'Khaja',price:150,available:true},
    {id:'p8',name:'Cold Coffee',category:'Drinks',price:120,available:true},
  ],
  orders: [], expenses: [], customers: [],
  tables: Array.from({length:8},(_,i)=>({id:`t${i+1}`,name:`Table ${i+1}`,seats:i<4?4:2,status:'Available' as const})),
  inventory: [{id:'i1',name:'Milk',unit:'Litre',quantity:12,minimum:4},{id:'i2',name:'Tea leaves',unit:'Kg',quantity:3,minimum:1},{id:'i3',name:'Cooking oil',unit:'Litre',quantity:8,minimum:2}],
  staff: [{id:'s1',name:'Owner',role:'Owner',status:'Active'},{id:'s2',name:'Cashier',role:'Cashier',status:'Active'}],
  settings: {theme:'light',receiptFooter:'Thank you for visiting!',modules:{pos:true,orders:true,menu:true,tables:true,kitchen:true,inventory:true,customers:true,expenses:true,reports:true,staff:true}},
  nextOrderNumber: 1,
};

export function loadData(): AppData {
  try {
    const raw = localStorage.getItem(KEY);
    if (!raw) return structuredClone(defaultData);
    const parsed = JSON.parse(raw) as Partial<AppData>;
    return { ...structuredClone(defaultData), ...parsed, settings: { ...defaultData.settings, ...(parsed.settings || {}), modules: { ...defaultData.settings.modules, ...(parsed.settings?.modules || {}) } } };
  } catch { return structuredClone(defaultData); }
}
export function saveData(data: AppData) { localStorage.setItem(KEY, JSON.stringify(data)); }
export function clearData() { localStorage.removeItem(KEY); }
export function downloadBackup(data: AppData) {
  const blob = new Blob([JSON.stringify({product:'RestoFlow',version:1,exportedAt:new Date().toISOString(),data},null,2)],{type:'application/json'});
  const url = URL.createObjectURL(blob); const a = document.createElement('a'); a.href=url; a.download=`restoflow-backup-${new Date().toISOString().slice(0,10)}.json`; a.click(); URL.revokeObjectURL(url);
}
