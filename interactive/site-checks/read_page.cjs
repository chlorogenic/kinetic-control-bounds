const { chromium } = require("playwright-core");
const { pathToFileURL } = require("node:url");
const assert = require("node:assert/strict");
(async()=>{
 const options=process.env.CHROME_BIN?{executablePath:process.env.CHROME_BIN}:{channel:"chrome"};
 const browser=await chromium.launch({...options,headless:true});
 try {
  const page=await browser.newPage({viewport:{width:1280,height:900}});
  const errors=[];page.on("pageerror",e=>errors.push(String(e)));
  const url=pathToFileURL(process.argv[2]).href;
  await page.goto(url);
  const numbers=await page.evaluate(()=>{
    const el=id=>document.getElementById(id);
    const set=(id,v)=>{el(id).value=v;el(id).dispatchEvent(new Event('input'))};
    function trace(color) {
      const d=document.querySelector('#chart path[stroke="'+color+'"]').getAttribute('d');
      const vertices=d.match(/[ML][0-9.]+ [0-9.]+/g);
      if(vertices.length!==601)throw Error('wrong sample count');
      return vertices.map((pair,i)=>{
        const [x,y]=pair.slice(1).split(' ').map(Number);
        if(Math.abs(x-44-70*(i/100))>1e-8)throw Error('wrong sample time');
        return (199-y)/185;
      })
    }
    const slider=el("alpha");
    const profiles=[];
    for(let i=0;i<=Math.round((slider.max-slider.min)/slider.step);i++){
      set("alpha",(Number(slider.min)+i*Number(slider.step)).toFixed(2));
      const a=2**Number(slider.value),{r,ss,peak,tp,response}=dimerProfile(a);
      const arrays=[r,2].map(k=>Array.from({length:601},(_,j)=>response(j/100,k)));
      const dots=Array.from(document.querySelectorAll('#chart circle'),x=>[(x.cx.baseVal.value-44)/70,(199-x.cy.baseVal.value)/185]);
      const exact=Array.from(document.querySelectorAll('#chart circle'),x=>[(Number(x.getAttribute('cx'))-44)/70,(199-Number(x.getAttribute('cy')))/185]);
      const st=(199-Number(document.querySelector('#chart path[stroke="#172e3b"]').getAttribute('d').slice(4,-4)))/185;
      profiles.push({a,r,ss,peak,tp,arrays,st,svg:[trace('#00695e'),trace('#aa461e')],exact,dots,labels:[...document.querySelectorAll('.legend b')].map(e=>Number(e.textContent))});
    }
    const rows=[...document.querySelectorAll('#raf tbody tr')];
    const raf=rows.map(row=>[...row.cells].map(cell=>cell.firstChild.textContent));
    const brackets=rows.map(row=>[...row.querySelectorAll('.bracket')].map(x=>x.textContent));
    return {profiles,raf,brackets};
  });
  numbers.ranges={};
  for(const lang of ['zh-CN','en']){
   if(lang==='en')await page.click('#switch');
   numbers.ranges[lang]=await page.evaluate(()=>{
    const el=id=>document.getElementById(id),inp=el('ratio'), out=[];
    const slider=el("uncert");
    for(let h=+slider.min;h<=+slider.max;h+=+slider.step){
     slider.value=h;slider.dispatchEvent(new Event('input'));
     if(el("spread").value!=="±"+h+"%")throw Error("wrong range");
     for(let i=+inp.min;i<=+inp.max;i+=+inp.step){
     inp.value=i;inp.dispatchEvent(new Event('input'));
     out.push({h,q:+el("kappa").value,interval:el("boundsB").textContent.split('–').map(Number),order:el('decision').dataset.order,left:parseFloat(el('barB').style.left),width:parseFloat(el('barB').style.width)});
    }
    }
    slider.value=20;slider.dispatchEvent(new Event('input'));
    return out;
   });
   for(const [preset,order] of [[10,"reverse"],[20,"overlap"],[40,"same"]]){
    await page.locator('[data-q="'+preset+'"]').click();
    assert.equal(await page.locator('#decision').getAttribute('data-order'),order);
   }
   await page.locator('a[href="#geometry"]').click();
   await page.waitForSelector('#geometry[open]',{timeout:2500});
   await page.evaluate(()=>document.querySelectorAll('details').forEach(e=>e.open=true));
   const pageText=await page.locator('main').innerText();
   for(const word of ['η = 0.5','K3e','u₀ ≥ 1/γ','ρon = 1','K2b','K4c','TAK','kturn/kon','2.45','2.30'])assert.ok(pageText.includes(word),word);
   for(const word of ['0.1–0.2','(0.9, 0.3)','5 类已证明','LOCAL PREVIEW'])assert.ok(!pageText.includes(word),word);
   for(const w of [1280,768,390,320]){
     await page.setViewportSize({width:w,height:850});
     assert.equal(await page.evaluate(()=>document.documentElement.scrollWidth>innerWidth),false);
     const bad=await page.evaluate(()=>Array.from(document.querySelectorAll('a[href^="#"]')).filter(a=>!document.getElementById(a.hash.slice(1))).map(a=>a.href));
     assert.deepEqual(bad,[]);
   }
  }
  assert.deepEqual(errors,[]);
  process.stdout.write(JSON.stringify(numbers));
 }finally{await browser.close()}
})().catch(err=>{console.error(err);process.exit(1)});
