const {chromium}=require("playwright-core");
(async()=>{
const browser=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox','--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader','--disable-dev-shm-usage','--autoplay-policy=no-user-gesture-required']})
console.log(browser.version())
for(const lieu of [process.env.LIEU])for(const v of ['avant','apres','apres','avant']){
 const page=await browser.newPage({viewport:{width:640,height:360}})
 let n=0
 page.on('console',m=>{if(n++<16||/DEBUT|CADRE|FIN /.test(m.text()))console.log(m.text().slice(0,200))})
 page.on('pageerror',e=>console.log(String(e).slice(0,160)))
 await page.goto('http://127.0.0.1:8000/'+v+'/?'+lieu)
 await page.waitForFunction(()=>window.mesure>0,null,{timeout:150000})
 console.log('FPS',lieu,v,await page.evaluate(()=>window.mesure))
 await page.close()
}
await browser.close()
})().catch(e=>{console.error(e);process.exit(1)})