const {chromium}=require('playwright');const fs=require('fs');(async()=>{const b=await chromium.launch({args:['--no-proxy-server']});
const tag=process.argv[2];const W=+(process.argv[4]||390),H=+(process.argv[5]||844);const p=await b.newPage({viewport:{width:W,height:H},locale:process.env.L||'ru'});
const errs=[];p.on('console',m=>{if(m.type()==='error')errs.push(m.text().slice(0,200))});p.on('pageerror',e=>errs.push('PE '+String(e).slice(0,200)));
await p.route(/gstatic\.com\/flutter-canvaskit\/[^/]+\//,r=>{const f='/home/user/quiz_master/next/apps/quiz_app/build/web/canvaskit/'+r.request().url().split(/flutter-canvaskit\/[^/]+\//)[1];r.fulfill({body:fs.readFileSync(f),contentType:f.endsWith('.wasm')?'application/wasm':'text/javascript'})});
await p.route(/google-analytics/,r=>r.abort());await p.route(/fonts\.gstatic/,r=>{try{const b=require('child_process').execFileSync('curl',['-sf',r.request().url()],{maxBuffer:3e7});console.log(r.request().url());r.fulfill({body:b,headers:{'access-control-allow-origin':'*','content-type':'font/woff2'}})}catch(e){r.abort()}});
await p.goto("http://127.0.0.1:18091"+(process.env.U||"/"),{waitUntil:'commit'});await p.waitForTimeout(9000);
let i=0;const shot=async()=>{await p.screenshot({path:`${tag}-${i++}.png`,timeout:15000}).catch(e=>console.log('fail'))};
// steps: ["c",x,y,shot] click; ["t","text"] type; ["w",dy] wheel; ["s"] shot; ["d",x1,y1,x2,y2] drag; ["z",ms]
for(const s of JSON.parse(process.argv[3])){
 if(s[0]=='c'){await p.mouse.click(s[1],s[2]);await p.waitForTimeout(3500);if(s[3])await shot()}
 if(s[0]=='t'){await p.keyboard.type(s[1],{delay:70});await p.waitForTimeout(4000)}
 if(s[0]=='w'){await p.mouse.move(W/2,H/2);await p.mouse.wheel(0,s[1]);await p.waitForTimeout(2500)}
 if(s[0]=='d'){await p.mouse.move(s[1],s[2]);await p.mouse.down();await p.mouse.move(s[3],s[4],{steps:8});await p.mouse.up();await p.waitForTimeout(2500)}
 if(s[0]=='z')await p.waitForTimeout(s[1]);
 if(s[0]=='s')await shot()}
console.log(JSON.stringify([...new Set(errs)].slice(0,12)));await b.close()})()
