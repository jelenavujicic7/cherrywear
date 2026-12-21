import assert from 'node:assert/strict';
const host = process.env.FIRESTORE_EMULATOR_HOST;
assert.match(host ?? '', /^(127\.0\.0\.1|localhost):\d+$/);
const base = 'http://' + host + '/v1/projects/demo-cherrywear/databases/(default)/documents/';
const encode = x => Buffer.from(JSON.stringify(x)).toString('base64url');
let checks = 0;
async function check(user, path, status, fields, method) {
  checks++;
  const token = user === 'owner' ? user : encode({alg:'none'}) + '.' +
    encode({sub:user, user_id:user, email:user+'@example.org', aud:'demo-cherrywear',
      iat:Math.floor(Date.now()/1000), exp:Math.floor(Date.now()/1000)+600}) + '.';
  const response = await fetch(base + path, {
    method: method ?? (fields ? 'PATCH' : 'GET'),
    headers: user ? {Authorization:'Bearer '+token, 'Content-Type':'application/json'} : {},
    body: fields && JSON.stringify({fields})
  });
  assert.equal(response.status,status,path+' '+user+' '+await response.text());
}
const str = stringValue => ({stringValue});
const profile = {userId:str('a'),userName:str('Ana'),userEmail:str('a@example.org'),
  createdAt:{timestampValue:new Date().toISOString()},userImage:str(''),
  userCart:{arrayValue:{}},userWish:{arrayValue:{}}};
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
await check('b','products/p',200,{title:str('Test')});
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
const product = {title:str('Top'),stock:{integerValue:'5'}};
await check('shop','products/top',200,product);
await check('shop','products/top',200,{...product,stock:{integerValue:'3'}});
await check('b','products/top',403,product);
await check('b','products/top',403,undefined,'DELETE');
await check('shop','products/top',200,undefined,'DELETE');
await check('shop','banners/1',403,{image:str('test')});
await check('b','banners/1',200,{image:str('test')});
await check('shop','banners/1',403,{image:str('replacement')});
await check('shop','banners/1',200,undefined,'DELETE');
await check('owner','admins/shop',200,{active:{booleanValue:true}});
await check('shop','banners/2',403,{image:str('test')});
console.log(checks+' checks passed');
