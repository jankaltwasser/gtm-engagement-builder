// node tests/pruefen.cjs · No npm packages needed. Only run with this kit's own template.
'use strict';
const fs = require('node:fs');
const assert = require('node:assert/strict');
const path = require('node:path');
const base = path.resolve(__dirname,'..');
const tpl = fs.readFileSync(path.join(base,'template.tpl'),'utf8');
const parts = tpl.split(/^___([A-Z_]+)___\s*$/m);
const section = {};
for(let i=1;i<parts.length;i+=2) section[parts[i]]=parts[i+1].trim();
const source = section.SANDBOXED_JS_FOR_WEB_TEMPLATE;
const execute = new Function('data','require','"use strict";\n' + source);
let n = 0;
function test(name, fn) {
  try {fn(); console.log('OK', ++n, name);}
  catch(e) {console.error('FAIL',name); throw e;}
}
const types = x => x===null?'null':Array.isArray(x)?'array':typeof x;
const api = {makeString:String, makeNumber:Number, getType:types, Math, Object:{keys:Object.keys},
   JSON:{stringify:JSON.stringify,parse:x=>{try{return JSON.parse(x)}catch{}}},
   toBase64:s=>Buffer.from(s).toString('base64')};
const def = {scope:'page',profile:'website_v1',signal:'sl_engaged',slot:'1',minutes:'30',output:'push',source:'simple',first:'a',second:'b',reset:'sl_demo_reset'};
const cookie = {scope:'cookie',cmp:'granted'};
function rules(rows,mode='all',threshold='2') {
  return {source:'advanced',rules:rows.map(r=>typeof r==='string'?{eventName:r}:r),mode,threshold};
}
function env(fields={}) {
  const x={cfg:{...def,...fields}, uid:0, now:1700000000000, memory:{},cookies:{}, messages:[],out:[],writes:[],captures:[],logs:[], listeners:[], allowed:true, copies:0, reads:0, calls:[], blocked:false,success:0, failure:0};
  const mocks={...api,templateStorage:{getItem:k=>x.memory[k], setItem:(k,v)=>{x.memory[k]=v},removeItem:k=>{delete x.memory[k]}},
    getTimestampMillis:()=>x.now, isConsentGranted:k=>{assert.equal(k,'analytics_storage');return x.allowed},
    addConsentListener:(k,fn)=>x.listeners.push(fn),
    getCookieValues:(k,decode)=>{x.reads++;assert.equal(decode,false);return x.conflict?['x','y']:x.cookies[k]?[x.cookies[k]]:[]},
    setCookie:(k,v,o,enc)=>{x.writes.push({k,v,o,enc});if(x.blocked)return;if(o['max-age']===0)delete x.cookies[k];else x.cookies[k]=v;},
    logToConsole:(...args)=>x.logs.push(args),
    createQueue:k=>{assert.equal(k,'dataLayer');return event=>{x.out.push(event);if(x.onPush)x.onPush(event)}},
    copyFromDataLayer:k=>{assert.ok(['event','gtm.uniqueEventId'].includes(k));x.captures.push(k);return x.cur[k];},
    copyFromWindow:k=>{assert.equal(k,'dataLayer');x.copies++;return x.messages;}
  };
  x.run=()=>{
    const before=x.success+x.failure;
    execute({...x.cfg,gtmOnSuccess:()=>x.success++,gtmOnFailure:()=>x.failure++},k=>{assert.ok(k in mocks,k);return mocks[k]});
    assert.equal(x.success+x.failure,before+1);
  };
  x.send=(event,params={},uid=++x.uid)=>{
    x.cur={...params,event,'gtm.uniqueEventId':uid};x.messages.push(x.cur);x.run();
  };
  x.reload=()=>{x.memory={};x.listeners=[];x.uid=0;x.messages=[]};
  x.change=allowed=>{x.allowed=allowed;x.listeners.forEach(fn=>fn('analytics_storage',allowed))};
  return x;
}
test('Template sections, fields, selectors and permission scopes',()=>{
  assert.equal(JSON.parse(section.INFO).type,'TAG');
  assert.deepEqual(JSON.parse(section.INFO).containerContexts,['WEB']);
  const permissions=JSON.parse(section.WEB_PERMISSIONS).map(p=>p.instance);
  assert.deepEqual(permissions.map(p=>p.key.publicId).sort(),['access_consent','access_globals','access_template_storage','get_cookies','logging','read_data_layer','set_cookies']);
  const lookup=(id,name)=>permissions.find(p=>p.key.publicId===id).param.find(e=>e.key===name).value;
  assert.deepEqual(lookup('read_data_layer','keyPatterns').listItem.map(v=>v.string),['event','gtm.uniqueEventId']);
  assert.deepEqual(lookup('access_globals','keys').listItem[0].mapValue.map(o=>o.string??o.boolean),['dataLayer',true,true,false]);
  assert.equal(lookup('logging','environments').string,'debug');
  assert.equal(lookup('get_cookies','cookieNames').listItem.length,5);
  assert.equal(lookup('set_cookies','allowedCookies').listItem.length,5);
  const fields=JSON.parse(section.TEMPLATE_PARAMETERS).flatMap(f=>[f,...(f.subParams||[])]);
  const names=fields.map(f=>f.name);
  assert.equal(new Set(names).size,names.length);
  for(const field of fields){
    for(const c of field.enablingConditions||[])assert.ok(fields.find(f=>f.name===c.paramName).selectItems.some(t=>t.value===c.paramValue));
    if(field.type==='SELECT')assert.ok(field.selectItems.some(o=>o.value===field.defaultValue));
    for(const rule of field.valueValidators||[])if(rule.type==='REGEX'&&field.defaultValue)assert.match(field.defaultValue,new RegExp(rule.args[0]));
  }
  for(const [,name] of source.matchAll(/\bdata\.(\w+)/g))assert.ok(names.includes(name)||['gtmOnSuccess','gtmOnFailure'].includes(name),name);
  assert.deepEqual(fields.find(f=>f.name==='rules').paramTableColumns.map(c=>c.param.name),['eventName','path','op','value','min','must']);
});
// Execute the Code tab with the setup and individual scenarios embedded in the YAML.
const [scenarioText,setupText]=section.TESTS.split('\nsetup: |-\n');
const editor=[...scenarioText.matchAll(/^- name: (.+)\n  code: \|-\n((?:    .+(?:\n|$))+)/gm)];
assert.equal(editor.length,10);
for(const [,name,body] of editor)test('Editor / '+name,()=>{
  const mocked={...api},seen=new Set();
  const mock=(name,fn)=>{mocked[name]=fn};
  const runCode=data=>execute({...data,gtmOnSuccess:()=>{},gtmOnFailure:()=>assert.fail('gtmOnFailure')},k=>{
    if(typeof mocked[k]!=='function')return mocked[k];
    return (...args)=>{seen.add(k);return mocked[k](...args)};
  });
  const assertThat=v=>({isEqualTo:expected=>assert.deepEqual(v,expected)});
  const assertApi=k=>({wasNotCalled:()=>assert.ok(!seen.has(k))});
  new Function('mock','mockObject','runCode','assertThat','assertApi',setupText+'\n'+body)(mock,mock,runCode,assertThat,assertApi);
});
test('One event per window, no deep copy for names, no cookie, exact payload',()=>{
  const x=env(); x.send('x');x.send('b');x.now+=50;x.send('a');x.send('b');x.send('sl_engaged');
  assert.equal(x.reads+x.writes.length+x.copies,0);assert.equal(x.listeners.length,1);
  assert.deepEqual(x.out,[{event:'sl_engaged',sl_engagement:{profile:'website_v1',qualified:true,mode:'all',matched:2,required:2,total:2,last_rule:1,elapsed_ms:50,window_minutes:30,scope:'page'}}]);
});
test('First matching hit starts a non-sliding window',()=>{
  const x=env({minutes:'1'});x.send('unknown');x.now+=300000;x.send('a');x.now+=59999;x.send('a');x.now++;x.send('b');assert.equal(x.out.length,0);x.send('a');assert.equal(x.out.length,1);x.now+=60000;x.send('b');x.send('a');assert.equal(x.out.length,2);
});
test('Page scope forgets partial progress after reload',()=>{
  const x=env();x.send('a');x.reload();x.send('b');assert.equal(x.out.length,0);
});
test('Cookie survives navigation, absolute expiry, Secure, no domain; no second signal on reload',()=>{
  const x=env(cookie);x.send('a');x.reload();x.now+=15000;x.send('b');x.reload();x.send('a');x.send('b');
  assert.equal(x.out.length,1);assert.equal(x.writes.length,2);assert.equal(x.writes[0].o['max-age'],1800);
  assert.deepEqual(x.writes[1].o,{path:'/',secure:true,samesite:'Lax','max-age':1785});
  assert.equal(x.writes[1].k,'sl_eng_1');assert.equal(x.writes[1].enc,false);
  assert.match(x.cookies.sl_eng_1,/^1\.website_v1\./);x.send('sl_demo_reset');assert.deepEqual(x.cookies,{});
});
test('Revocation after partial progress removes cookie; no replay',()=>{
  const x=env(cookie);x.send('a');x.change(false);assert.deepEqual(x.cookies,{});const reads=x.reads;
  x.send('b');assert.equal(x.reads,reads);x.change(true);x.send('b');assert.equal(x.out.length,0);
});
test('Consent denied skips inputs and cookie operations',()=>{
  for(const fields of [cookie,{...cookie,cmp:'denied'},{...cookie,cmp:'yes'},{...cookie,cmp:false}]){
    const x=env(fields);if(fields===cookie)x.allowed=false;x.send('a');x.send('b');
    assert.equal(x.captures.length+x.reads+x.writes.length+x.out.length,0);
  }
});
test('Consent listener clears in-page state',()=>{
  const x=env();x.send('a');x.change(false);x.change(true);x.send('b');assert.equal(x.out.length,0);
});
test('Blocked or ambiguous cookie fails closed',()=>{
  for(const flag of ['blocked','conflict']){const x=env(cookie);x[flag]=true;x.send('a');x.send('b');assert.equal(x.failure,2);assert.equal(x.out.length,0);}
});
test('Tampered, expired or future cookie cannot complete a profile',()=>{
  const x=env(cookie);x.send('a');const good=x.cookies.sl_eng_1;
  for(const bad of ['x','1','',good.replace(/^0/,'1'),good.slice(0,-3)+'9.0',good.replace(String(x.now),String(x.now+1)),good.replace(String(x.now),String(x.now-1800000)),good.slice(0,-3)+'-1.0']){
    x.cookies.sl_eng_1=bad;x.send('b');assert.equal(x.out.length,0);
  }
});
test('Change of definition invalidates progress',()=>{
  const x=env(cookie);x.send('a');x.cfg.second='c';x.send('c');assert.equal(x.out.length,0);
});
test('Independent slots on one page',()=>{
  const x=env();x.send('a');x.cfg.slot='2';x.send('b');assert.equal(x.out.length,0);x.cfg.slot='1';x.send('b');assert.equal(x.out.length,1);
});
test('No loop and state marked before output',()=>{
  const x=env();x.send('a');x.onPush=()=>assert.match(x.memory.sl_eng_1,/^1\./);x.send('b');x.send(x.out[0].event);assert.equal(x.out.length,1);
});
test('Unique ID dedupes a second execution even with repeat required',()=>{
  const x=env(rules([{eventName:'a',min:'2'},'b']));x.send('a');x.run();x.send('b');assert.equal(x.out.length,0);x.send('a');assert.equal(x.out.length,1);
});
test('Sequence consumes one hit at a time including repeated names',()=>{
  const x=env(rules(['a','a','b'],'sequence'));x.send('a');x.send('b');assert.equal(x.out.length,0);x.send('a');x.send('b');assert.equal(x.out.length,1);
});
test('Same name with disjoint parameter values',()=>{
  const x=env(rules(['case','contact'].map(value=>({eventName:'click',path:'type',value}))));
  x.send('click',{type:'case'});x.send('click',{type:'case'});assert.equal(x.out.length,0);x.send('click',{type:'contact'});assert.equal(x.out.length,1);
});
test('Two out of three with three mandatory rows',()=>{
  const x=env(rules(['a','b','c'].map(eventName=>({eventName,must:'yes'})),'any'));x.send('a');x.send('b');assert.equal(x.out.length,0);x.send('c');assert.equal(x.out[0].sl_engagement.required,3);
});
test('Paths in arrays and strict message ID even if last queued item differs',()=>{
  const x=env(rules(['a',{eventName:'b',path:'items.0.price',op:'gte',value:'30.50'}]));
  x.send('a');x.cur={event:'b','gtm.uniqueEventId':4};x.messages.push({...x.cur,items:[{price:30.5}]},{event:'b','gtm.uniqueEventId':5,items:[{price:0}]});x.run();assert.equal(x.out.length,1);
});
test('Missing, ambiguous, wrong-name and unidentifiable records are ignored',()=>{
  for(const messages of [[],[{},null],['old'],[{event:'x','gtm.uniqueEventId':9,target:'contact'}],Array(2).fill({event:'sl_demo_cta','gtm.uniqueEventId':9,target:'contact'})]){
    const x=env({source:'demo'});x.send('sl_demo_case');x.cur={event:'sl_demo_cta','gtm.uniqueEventId':9};x.messages=messages;x.run();assert.equal(x.out.length,0);x.send('sl_demo_cta',{target:'contact'},null);assert.equal(x.out.length,0);
  }
});
test('Wrapped object with current ID',()=>{
  const x=env({source:'demo'});x.send('sl_demo_case');x.cur={event:'sl_demo_cta','gtm.uniqueEventId':9};x.messages=[{wrapped:{...x.cur,target:'contact'}}];x.run();assert.equal(x.out.length,1);
});
test('No cookie or log containing raw attributes',()=>{
  const x=env({...cookie,debug:true,...rules(['a',{eventName:'b',path:'item',op:'contains',value:'private'}])});
  x.send('a');x.send('b',{item:'very-private-value',other:'sensitive'});assert.equal(x.out.length,1);
  assert.doesNotMatch(JSON.stringify([x.cookies,x.out,x.logs]),/private|sensitive/);
});
for(const [op,value,yes,no] of [
  ['eq','0',0,'00'],['eq','false',false,'False'],['neq','red','blue','red'],['contains','eat','great','EAT'],['starts','pro','product','improve'],['in','a | b | c','b','B'],['gte','1.5',1.5,'1,5'],['lte','0',-1,false],['exists','',false,' ']
]) test('Comparison '+op+' / '+String(value),()=>{
  const x=env(rules(['a',{eventName:'b',path:'ctx.p',op,value}]));x.send('a');
  for(const p of [undefined,null,{},[],no])x.send('b',{ctx:{p}});
  assert.equal(x.out.length,0);x.send('b',{ctx:{p:yes}});assert.equal(x.out.length,1);
});
test('Invalid rules or output cannot silently qualify',()=>{
  const bad=[{first:'b'},{first:''},{first:'sl_engaged'},{first:'sl_demo_reset'},{first:'gtm.js'},{signal:'a b'},{slot:'6'},{minutes:1441},{minutes:'0'},{output:'store'},{profile:'x.1'},rules(['a']),rules(['a','b'],'any','3'),rules(['a','b'],'any','1'),rules([{eventName:'a',min:100},'b']),rules(['a',{eventName:'b',path:'test',op:'gte',value:'NaN'}]),rules(['a',{eventName:'b',path:'__proto__.x',op:'exists'}]),rules(['a',{eventName:'b',path:'test',op:'eq'}]),rules(['a',{eventName:'b',op:'contains',value:'x'}]),rules(['a',{eventName:'b',path:'test',op:'in',value:'a||b'}]),rules(Array.from({length:21},(_,i)=>'e'+i))];
  for(const cfg of bad){const x=env(cfg);x.send('a');assert.equal(x.failure,1,JSON.stringify(cfg));assert.equal(x.out.length,0);}
});
test('All 3-event inputs of length 5 agree with independent two-of-three oracle',()=>{
  for(let i=0;i<243;i++){
    const x=env(rules(['a','b','c'],'any'));const seen=new Set();
    for(let j=0;j<5;j++){const v='abc'[Math.floor(i/(3**j))%3];seen.add(v);x.send(v);assert.equal(x.out.length,seen.size>=2?1:0);}
  }
});
test('Lab uses the template code unchanged',()=>{
  const html=fs.readFileSync(path.join(base,'docs','index.html'),'utf8').replace(/\r\n/g,'\n');
  assert.ok(html.includes(source.replace(/\r\n/g,'\n')));
});
const travel=rules(['date_change',{eventName:'gallery_view',path:'type',op:'eq',value:'hotel'},{eventName:'clickout',path:'destination',op:'eq',value:'partner',must:'yes'}],'any','2');
test('Travel: repeated gallery, required clickout, no second event',()=>{
  const x=env(travel);
  for(let i=0;i<3;i++) x.send('gallery_view',{type:'hotel'});
  x.send('date_change');assert.equal(x.out.length,0);
  x.send('clickout',{destination:'partner'});x.send('clickout',{destination:'partner'});
  assert.equal(x.out.length,1);assert.equal(x.out[0].sl_engagement.matched,3);
  assert.equal(x.out[0].sl_engagement.required,2);
});
test('Travel: either order qualifies and the last rule reflects the last action',()=>{
  const x=env(travel);x.send('clickout',{destination:'partner'});x.send('date_change');
  assert.equal(x.out.length,1);assert.equal(x.out[0].sl_engagement.last_rule,1);
});
test('Travel: no inherited destination and no matching on city gallery',()=>{
  const x=env(travel);x.send('gallery_view',{type:'city'});x.send('date_change',{destination:'partner'});
  x.send('clickout');assert.equal(x.out.length,0);
  x.send('clickout',{destination:'partner'});assert.equal(x.out.length,1);
  assert.equal(x.out[0].sl_engagement.matched,2);
});
test('Travel: different hotel IDs still count in a single profile',()=>{
  const x=env(travel);x.send('gallery_view',{type:'hotel',hotel_id:'A'});
  x.send('clickout',{destination:'partner',hotel_id:'B'});assert.equal(x.out.length,1);
});
test('Article: exact two-rule result and reset in page scope',()=>{
  const x=env({...travel,profile:'hotel_v1'});
  x.send('sl_demo_reset');x.send('date_change');x.send('gallery_view',{type:'city'});x.send('clickout',{destination:'partner'});
  assert.equal(x.out.length,1);
  assert.deepEqual(x.out[0].sl_engagement,{profile:'hotel_v1',qualified:true,mode:'any',matched:2,required:2,total:3,last_rule:3,elapsed_ms:0,window_minutes:30,scope:'page'});
  x.send('sl_demo_reset');x.send('clickout',{destination:'partner'});assert.equal(x.out.length,1);
});

console.log(n+' checks passed, including '+editor.length+' editor scenarios. Local mocks only.');
