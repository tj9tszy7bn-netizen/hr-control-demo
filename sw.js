const cacheName='retail3-'+self.registration.scope
const files=['./','./index.html','./manifest.webmanifest','./assets/icon.svg']
self.addEventListener('install',event=>event.waitUntil(caches.open(cacheName).then(c=>c.addAll(files)).then(()=>self.skipWaiting())))
self.addEventListener('activate',event=>event.waitUntil(self.clients.claim()))
self.addEventListener('fetch',event=>{
 const req=event.request
 if(req.method!=='GET'||!req.url.startsWith(self.registration.scope))return
 event.respondWith((async()=>{
 const c=await caches.open(cacheName)
 try{
 const res=await fetch(req)
 if(res.ok&&files.some(f=>new URL(f,self.registration.scope).href===req.url))await c.put(req,res.clone())
 return res
 }catch{return await c.match(req)||(req.mode==='navigate'?await c.match('./index.html'):Response.error())}
 })())
})
