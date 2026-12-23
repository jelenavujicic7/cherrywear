import assert from 'node:assert/strict';
const host = process.env.FIRESTORE_EMULATOR_HOST;
assert.match(host ?? '', /^(127\.0\.0\.1|localhost):\d+$/);
const base = 'http://' + host + '/v1/projects/demo-cherrywear/databases/(default)/documents/';
const encode = x => Buffer.from(JSON.stringify(x)).toString('base64url');
let checks = 0;
async function check(user, path, status, fields, method, commit = false) {
  checks++;
  const token = user === 'owner' ? user : encode({alg:'none'}) + '.' +
    encode({sub:user, user_id:user, email:user+'@example.org', aud:'demo-cherrywear',
      iat:Math.floor(Date.now()/1000), exp:Math.floor(Date.now()/1000)+600}) + '.';
  const response = await fetch(commit ? base.slice(0,-1)+':commit' : base + path, {
    method: method ?? (fields ? 'PATCH' : 'GET'),
    headers: user ? {Authorization:'Bearer '+token, 'Content-Type':'application/json'} : {},
    body: fields && JSON.stringify(Array.isArray(fields)?{writes:fields}:commit ? {writes:[{
      update:{name:'projects/demo-cherrywear/databases/(default)/documents/'+path,fields},
      updateMask:{fieldPaths:Object.keys(fields)},
      updateTransforms:[{fieldPath:'stockUpdatedAt',setToServerValue:'REQUEST_TIME'}]
    }]} : {fields})
  });
  assert.equal(response.status,status,path+' '+user+' '+await response.text());
}
const str = stringValue => ({stringValue});
const profile = {userId:str('a'),userName:str('Ana'),userEmail:str('a@example.org'),
  createdAt:{timestampValue:new Date().toISOString()},userImage:str(''),
  userCart:{arrayValue:{}},userWish:{arrayValue:{}}};
await check('a','users/a',200,profile);
const list = (...rows) => ({arrayValue:{values:rows.map(fields=>({mapValue:{fields}}))}});
const medium = {cartId:str('sive:M'),productId:str('sive'),size:str('M'),quantity:{integerValue:'1'}};
const large = {...medium,cartId:str('sive:L'),size:str('L')};
const favorites = list({productId:str('zebra'),wishlistId:str('zebra')});
const filled = {...profile,userCart:list(medium,large),userWish:favorites};
await check('a','users/a',200,filled);
await check('b','users/a',403,filled);
await check(null,'users/a',403,filled);
await check('a','users/a',200,{...filled,userCart:list({...medium,quantity:{integerValue:'3'}})});
await check('a','users/a',200,{...filled,userCart:list()});
await check('a','users/a',403,{...filled,userWish:str('bad')});
await check('a','users/a',403,{...filled,userCart:str('bad')});
await check('a','users/a',200,profile);
await check('a','users/a',200,{...profile,userName:str('Ana A')});
const edited = {...profile,userAddress:str('Test 1'),userPhone:str('0612345678'),userImage:str('iVBORw==')};
await check('a','users/a',200,edited);
await check('a','users/a',200,{...edited,userImage:str('')});
await check('a','users/a',403,{...edited,userPhone:{integerValue:'1'}});
await check('a','users/a',403,{...edited,userEmail:str('changed@example.org')});
await check('b','users/a',403,edited);
await check('c','users/c',200,{...edited,userId:str('c'),userEmail:str('c@example.org')});
await check('b','users/a',403);
await check(null,'users/a',403);
await check('a','users/a',403,{...profile,admin:{booleanValue:true}});
await check('a','admins/a',403,{});
await check('a','products/p',403,{title:str('Test')});
await check('owner','admins/b',200,{active:{booleanValue:true}});
const bySize = (s,m,l) => ({mapValue:{fields:{
  S:{integerValue:String(s)},M:{integerValue:String(m)},L:{integerValue:String(l)}
}}});
const item = {stockBySize:bySize(0,0,0),productId:str('p'), productTitle:str('Top'), productPrice:str('500 RSD'),
  productCategory:str('Kompleti'), productDescription:str(''), productImage:str('assets/test.png'),
  images:{arrayValue:{}}, createdAt:{timestampValue:new Date().toISOString()},
  stock:{integerValue:'0'}, productQuantity:str('0')};
await check('b','products/p',200,item);
await check('b','products/p',200,{...item,productTitle:str('Test')});
await check('a','products/p',403,item);
await check('b','products/p',403,{...item,productQuantity:str('12')});
await check('b','products/p',403,{...item,stock:{integerValue:'12'},productQuantity:str('12')});
await check('b','products/x',403,{...item,productId:str('x'),stock:{integerValue:'1'},productQuantity:str('1')});
await check(null,'products/p',200);
await check('owner','orders/1',200,{userId:str('a')});
await check('a','orders/1',200);
await check('b','orders/1',403);
// "owner" is the emulator's privileged seed token. Use a normal UID for the shop owner.
await check('a','owners/a',403,{});
await check('owner','owners/shop',200,{active:{booleanValue:true}});
await check('shop','owners/shop',200);
await check('b','admins/b',200);
await check('a','admins/a',404);
await check('a','owners/shop',403);
await check('b','owners/shop',403);
await check('shop','admins/b',403);
await check(null,'owners/shop',403);
await check('shop','owners/shop',403,undefined,'DELETE');
await check('b','admins/b',403,{active:{booleanValue:false}});
await check('a','users/a',403,{...profile,role:str('owner')});
await check('shop','orders/1',200);
const order = {userId:str('a'),status:str('Poslata')};
await check('shop','orders/1',200,order);
await check('shop','orders/1',200,{...order,status:str('Isporučena')});
await check('shop','orders/1',403,{...order,total:str('0')});
await check('shop','orders/1',403,{...order,status:str('invalid')});
await check('a','orders/1',403,order);
await check('b','orders/1',403,order);
const product = {...item,stockBySize:bySize(1,2,2),productId:str('top'),stock:{integerValue:'5'},productQuantity:str('5')};
await check('shop','products/top',200,product);
await check('shop','products/top',200,{...product,productTitle:str('Test')});
const quantity = {stockBySize:bySize(1,0,2),stock:{integerValue:'3'},productQuantity:str('3')};
await check('b','products/top',403,quantity,'POST',true);
await check('a','products/top',403,quantity,'POST',true);
await check('shop','products/top',200,quantity,'POST',true);
await check('shop','products/top',403,{...quantity,stockBySize:bySize(1,1,2)},'POST',true);
await check('shop','products/top',403,{...quantity,stockBySize:bySize(-1,2,2)},'POST',true);
await check('b','products/top',403,{stockBySize:bySize(0,1,2)},'POST',true);
const {stockBySize, ...bag} = {...item,productCategory:str('Futrole'),productId:str('bag')};
await check('b','products/bag',200,bag);
await check('shop','products/bag',200,{stock:{integerValue:'4'},productQuantity:str('4')},'POST',true);
await check('shop','products/bag',403,quantity,'POST',true);
await check('shop','products/top',403,{stock:{integerValue:'-1'},productQuantity:str('-1')},'POST',true);
await check('shop','products/top',403,{...product,stock:{integerValue:'-1'},productQuantity:str('-1')});
await check('a','products/top',403,undefined,'DELETE');
await check('b','products/top',403,{...product,stock:{integerValue:'4'},productQuantity:str('4')});
await check('b','products/top',403,undefined,'DELETE');
await check('shop','products/top',200,undefined,'DELETE');
const banner = {image:str('aW1hZ2U='), createdAt:{timestampValue:new Date().toISOString()}};
await check('shop','banners/1',403,banner);
await check('a','banners/1',403,banner);
await check(null,'banners/1',403,banner);
await check('b','banners/1',200,banner);
await check(null,'banners/1',200);
await check('a','banners/1',200);
await check('a','banners/1',403,undefined,'DELETE');
await check(null,'banners/1',403,undefined,'DELETE');
await check('b','banners/extra',200,banner);
await check('b','banners/extra',200,undefined,'DELETE');
await check('shop','banners/1',403,{image:str('replacement')});
await check('shop','banners/1',200,undefined,'DELETE');
await check('owner','admins/shop',200,{active:{booleanValue:true}});
await check('shop','banners/2',403,{image:str('test')});
const write = (path,fields) => ({update:{name:base.split('/v1/')[1]+path,fields},
  updateMask:{fieldPaths:Object.keys(fields)}});
const obj = fields => ({mapValue:{fields}});
const sale = {previousOrders:{integerValue:"0"},orderId:str('sale'),userId:str('a'),userEmail:str('a@example.org'),
  delivery:str('Ana, Adresa 1'),payment:str('Gotovina pouzećem'),giftWrap:{booleanValue:false},
  giftMessage:str(''),status:str('U obradi')};
const line = {productTitle:item.productTitle,productPrice:item.productPrice,
  quantity:{integerValue:'2'},sizes:bySize(0,2,0)};
await check('owner','products/top',200,product);
await check('owner','users/a',200,{...profile,userCart:list({...medium,productId:str('top'),cartId:str('top:M'),quantity:line.quantity})});
const purchase = (row,change=quantity)=>[
  {...write('orders/sale',{...sale,lines:obj({top:obj(row)})}),
    updateTransforms:[{fieldPath:'orderDate',setToServerValue:'REQUEST_TIME'}]},
  write('products/top',{...change,lastOrderId:str('sale')}),
  write('users/a',{userCart:list(),orderCount:{integerValue:'1'},lastOrderId:str('sale')})];
const buy = (writes,status=403)=>check('a','checkout',status,writes,'POST',true);
await buy(purchase({...line,productPrice:str('1 RSD')}));
await buy(purchase({...line,sizes:bySize(0,1,1)}));
await buy(purchase(line).slice(1));
await buy(purchase(line).slice(0,2));
await buy(purchase(line).filter((_,i)=>i!==1));
const fake = purchase(line);
fake[0].update.fields.previousOrders={integerValue:'11'};
await buy(fake);
await buy(purchase(line).slice(2));
await buy(purchase(line),200);
await buy([write('users/a',{orderCount:{integerValue:'2'},lastOrderId:str('sale')})]);
await buy(purchase(line));
await check('shop','orders/sale',200);
await check('b','orders/sale',403);
const ids = Array.from({length:8},(_,i)=>'set'+i);
for(const id of ids) await check('owner','products/'+id,200,{...product,productId:str(id)});
await check('owner','users/a',200,{...profile,userCart:list(...ids.map(id=>({
  ...medium,productId:str(id),cartId:str(id+':M'),quantity:line.quantity
})))});
await buy([
  {...write('orders/full',{...sale,orderId:str('full'),
    lines:obj(Object.fromEntries(ids.map(id=>[id,obj(line)])))}),
    updateTransforms:[{fieldPath:'orderDate',setToServerValue:'REQUEST_TIME'}]},
  ...ids.map(id=>write('products/'+id,{...quantity,lastOrderId:str('full')})),
  write('users/a',{userCart:list(),orderCount:{integerValue:'1'},lastOrderId:str('full')})
],200);
console.log(checks+' checks passed');
