const assert=require("node:assert/strict");
const { chromium }=require('playwright-core');
const fs=require("node:fs"),path=require('node:path');
const {pathToFileURL}=require('node:url');
const file=path.resolve(process.argv[2]);
const reference=fs.readFileSync(process.argv[3],'utf8').trim().split(/\r?\n/).slice(1);
const [close,same]=[(a,b,eps=1e-12)=>assert.ok(Math.abs(a-b)<eps,a+' vs '+b),assert.equal];
(async()=>{
 const options=process.env.CHROME_BIN?{executablePath:process.env.CHROME_BIN}:{channel:"chrome"};
 const b=await chromium.launch({...options,headless:true});
 try {
 const p=await b.newPage({viewport:{width:1290,height:910}}),errors=[];
 p.on('pageerror',e=>errors.push(String(e)));
 await p.goto(pathToFileURL(file).href);
 const resources=await p.evaluate(()=>Array.from(document.links,a=>a.getAttribute('href')));
 for(const r of resources.filter(a=>!a.includes('://')&&!a.startsWith('#'))){
   const f=path.resolve(path.dirname(file),r);
   assert.ok(fs.existsSync(f),f);
   if(f.endsWith('.pdf'))assert.ok(fs.readFileSync(f).subarray(0,5).toString()==='%PDF-');
 }
 const ids=await p.evaluate(()=>Array.from(document.querySelectorAll('[id]'),a=>a.id));
 same(ids.length,new Set(ids).size);
 for (const a of resources.filter(h=>h.startsWith('#'))) assert.ok(ids.includes(a.slice(1)),a);
 console.log('IDs, hash links, local PDFs valid',ids.length,resources.length);
 for(const lang of ['zh-CN','en']){
   if(lang==='en') await p.locator('#switch').click();
   same(await p.locator('html').getAttribute('lang'),lang);
   const button=async (key,v)=>{
    const it=p.locator('[data-'+key+'="'+v+'"]');await it.click();same(await it.getAttribute('aria-pressed'),'true');
    same(await p.locator('[data-'+key+'][aria-pressed="true"]').count(),1);
   };
   const paths=async id=>p.evaluate(id=>[...document.querySelectorAll(id+' path[stroke]')].map(e=>e.getAttribute('d').slice(1).split('L').map(t=>t.split(' ').map(Number))),id);
   for(const a of [1,10,100,1000]){
      await button('speed',a);
      const scores=await p.evaluate(()=>['rateLow','rateHigh','roundTime'].map(id=>document.getElementById(id).textContent));
      same(scores[0],(2*a/(1+a)).toFixed(2));
      same(scores[1],(8*a/(1+a)).toFixed(2));
      assert.ok(scores[2].includes(String((7*a+7)/a)));
      const curves=await paths('#rateplot');
      for(const [j,T] of [2,8].entries()){
        same(curves[j].length,301);
        for(let l=0;l<=300;l++){
          const speed=10**(l/100);
          close(curves[j][l][0],28+422*l/300,0.00051);
          close(curves[j][l][1],157-17*T*speed/(1+speed),0.00051);
        }
      }
   }
   console.log(lang,'4 generation speedups, 2 pass rates, 602 plotted vertices checked at each speed.');
   let first;
   for (const axis of ['out','in']){
     await button('axis',axis);
     for(const i of [0,1,2]){
       await button('why',i);
       const m=await paths('#potplot');
       if(axis==='out'){
         if(i===0)first=m;else assert.deepEqual(m,first);
       }
       if(axis==='in'&&i===1)assert.deepEqual(m[0],m[1]);
       const kap=[0.1,0.5,1.0][i],K=[2,10,20][i];
       const ins=axis==='in';
       const n=await p.locator('#new50').innerText(),parent=await p.locator('#parent50').innerText();
       same(n,(ins?K:20)+' nM');same(parent,(ins?10:100)+' nM');
       for(let j=0;j<2;j++){
         same(m[j].length,401);
         for(let l=0;l<=400;l++){
           const C=10**(-1+l/80),cin=ins?C:C*(j?0.1:kap);
           const y=cin/((j?10:K)+cin);
           close(m[j][l][0],47+l*410/400,0.00051);
           close(m[j][l][1],161-142*y,0.00051);
         }
       }
     }
   }
   for(const row of reference){
     const [a,...expected]=row.split(',');
     const observed=await p.evaluate(c=>networkReadings(c),Number(a));
     expected.forEach((v,j)=>{const [n,d=1]=v.split('/');close(observed[j],n/d)});
   }
   const labels=['1','2','4','8','16','∞'];
   for(const v of labels){
     await button('setting',v);
     let c=v==='∞'?Infinity:+v;
     const [a,d]=await p.evaluate(()=>[byId('cutRead').textContent,byId('bypRead').textContent]);
     const exact=reference.map(r=>r.split(',')).find(row=>row[0]===v);
     if(c<=4)assert.deepEqual([a,d],exact.slice(1));
     else if(c===Infinity)assert.deepEqual([a,d],['0','21/64']);
     else [a,d].forEach((value,i)=>{const [n,k]=exact[i+1].split('/');same(value,(n/k).toFixed(4))});
     const m=await paths('#scanplot');
     for(let l=0;l<=480;l++){
       const w=l/480,t=4*w,q=1-w;
       const u=(16*q*q+93/8*t*q)/(16*q*q+17*t*q+t*t);
       const h=(21/64)*t*(t-q)*(t-2*q)*(t-4*q)/((16*q*q+17*t*q+t*t)*(q*q+17*t*q/4+t*t));
       for(let j=0;j<2;j++){
         close(m[j][l][1],187-166*(u+j*h),0.00051);
         close(m[j][l][0],42+383*w,0.00051);
       }
     }
   }
   // Exact gaps for the plotted pair, including a fourth setting inside the scan window.
   for(const [v,delta] of [['1',0],['2',0],['3',9/7904],['4',0],['8',49/2376],['16',1323/17680]]){
     await button('setting',v);
     const [a,d]=await p.evaluate(c=>networkReadings(c),Number(v));
     close(Math.abs(a-d),delta);
     if(v==='3'){
       close(a,407/608);
       close(d,139/208);
       same(await p.locator('#cutRead').innerText(),(407/608).toFixed(4));
       same(await p.locator('#bypRead').innerText(),(139/208).toFixed(4));
     }
     for(const ep of ['0','0.01','0.02','0.04']){
       await button('eps',ep);
       const expected=delta===0?'same':delta>2*Number(ep)?'separate':'overlap';
       same(await p.locator('#precision').getAttribute('data-state'),expected);
       if(delta){
         const text=await p.locator('#precision').innerText();
         assert.ok(text.includes((2*Number(ep)).toFixed(2)));
         assert.ok(text.includes(expected==='separate'?'>':'≤'));
       }
     }
   }
   await button('setting','∞');
   same(await p.locator('#precision').getAttribute('data-state'),'limit');
   same(await p.locator('[data-eps]:disabled').count(),4);
   await button('setting','8');await button('eps','0.02');
   console.log(lang,'24 setting/error combinations, 6 absolute differences and limit state verified');
   for(const hash of ['budget-test','learning','usage','geometry','timing']){
     await p.locator('a[href="#'+hash+'"]').first().click();
     same(await p.locator('#'+hash).evaluate(el=>el.open),true);
   }
   await p.evaluate(()=>document.querySelectorAll('details').forEach(e=>e.open=true));
   for(const w of [320,375,390,428,600,768,850,870,920,1024,1136,1280,1440]){
     await p.setViewportSize({width:w,height:820});
     const broken=await p.evaluate(()=>[...document.querySelectorAll('figure,.picker,h1,section,.axes,table,.paper,.rail')].filter(e=>e.scrollWidth-e.clientWidth>2 && e.clientWidth).map(e=>e.id||e.className||e.tagName));
     assert.deepEqual(broken,[],lang+' '+w+': '+broken);
     same(await p.evaluate(()=>document.documentElement.scrollWidth>innerWidth),false);
   }
   console.log(lang,'6 exposure states, 7 clearance states, 7 exact CSV points, all SVG coordinates and 13 widths OK');
 }
 await p.goto(pathToFileURL(file).href+'?lang=en#learning');
 same(await p.locator('html').getAttribute('lang'),'en');
 same(await p.evaluate(()=>byId('learning').open),true);
 assert.deepEqual(errors,[]);
 console.log('No script errors. Direct language and disclosure links OK.');
 }finally{await b.close()}
})().catch(err=>{console.error(err);process.exit(1)})
