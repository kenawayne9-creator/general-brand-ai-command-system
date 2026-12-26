const { chromium, devices } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const out = require('path').join(__dirname, '..', 'site-check') + '/';
  const pages = [['home','/'],['compound-memberships','/pages/studio#memberships'],['marketing','/pages/standard-media-marketing'],['media','/pages/media']];
  const views = [['laptop',{viewport:{width:1366,height:850},deviceScaleFactor:2}],['phone',devices['iPhone 14']]];
  const report = [];
  for (const [vn,opts] of views) {
    const ctx = await b.newContext(opts);
    for (const [name,path] of pages) {
      const p = await ctx.newPage();
      const t0 = Date.now();
      await p.goto('https://generalbrandco.com'+path,{waitUntil:'load',timeout:60000});
      // shot at 0.6s to show what visitors see right away
      await p.waitForTimeout(600);
      if (name==='home' && vn==='laptop') {
        const nav = await p.evaluate(()=>{const it=[...document.querySelectorAll('.header__inline-menu .header__menu-item')].filter(e=>e.offsetParent);const tops=new Set(it.map(e=>Math.round(e.getBoundingClientRect().top)));return {items:it.length,rows:tops.size,first:it.slice(0,4).map(e=>e.textContent.trim())}});
        report.push('laptop menu: '+JSON.stringify(nav));
      }
      if (name==='compound-memberships') {
        await p.locator('#memberships, [id*=memberships]').first().scrollIntoViewIfNeeded().catch(()=>{});
        await p.waitForTimeout(1500);
        const btns = await p.$$eval('a[href*="/products/compound-"]', a=>a.map(x=>x.textContent.trim()+' -> '+x.getAttribute('href')));
        report.push(vn+' membership buttons: '+JSON.stringify(btns));
      }
      if (name!=='compound-memberships') {
        const vis = await p.evaluate(()=>{const b=[...document.querySelectorAll('main a.button, main .sd-btn, main .cmp-btn')].filter(e=>{const r=e.getBoundingClientRect();return r.top<innerHeight&&r.bottom>0&&r.width>0});return b.slice(0,3).map(e=>({t:e.textContent.trim().slice(0,30),op:getComputedStyle(e.closest('.sd-rv')||e).opacity}))});
        report.push(vn+' '+name+' buttons at 0.6s: '+JSON.stringify(vis));
      }
      await p.screenshot({path: out+`${vn}-${name}.png`});
      await p.close();
    }
    await ctx.close();
  }
  console.log(report.join('\n'));
  await b.close();
})();
