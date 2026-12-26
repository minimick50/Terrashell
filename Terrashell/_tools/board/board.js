const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch(); const p=await b.newPage({viewport:{width:1920,height:1080}});
await p.goto('file://'+process.argv[2]); await p.evaluate(()=>document.fonts.ready); await p.waitForTimeout(500);
const over=await p.evaluate(()=>[...document.querySelectorAll('.p')].map((s,i)=>{const f=s.querySelector('.foot'); if(!f) return ''; const top=f.getBoundingClientRect().top; const r=s.getBoundingClientRect(); let m=0; s.querySelectorAll('h1,h2,h3,p,li,.box,.i').forEach(e=>{if(e.closest('.foot'))return; const q=e.getBoundingClientRect(); m=Math.max(m,q.bottom); if(q.right>r.right-60) m=99999}); return m>top?`page ${i+1} runs over by ${Math.round(m-top)}`:''}).filter(Boolean));
console.log('layout:',over.length?over.join('; '):'fits');
await p.pdf({path:process.argv[3],width:'1920px',height:'1080px',printBackground:true,preferCSSPageSize:true}); await b.close();})();
