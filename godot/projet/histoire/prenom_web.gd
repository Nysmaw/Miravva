extends RefCounted

# Ce script est chargé uniquement dans le navigateur.
var retour
var fermer
func ouvrir(t:Dictionary, valider:Callable):
	retour=JavaScriptBridge.create_callback(func(args): valider.call_deferred(str(args[0])))
	JavaScriptBridge.eval("""window.miravvaPrenom=({ouvrir(t, envoyer) {
 const textes=JSON.parse(t);
 const f=document.createElement('form'), champ=document.createElement('input');
 const titre=document.createElement('label'), ok=document.createElement('button');
 f.style.cssText='position:fixed;inset:0;z-index:1000;background:#0a203bea;display:flex;flex-direction:column;align-items:center;gap:12px;padding:max(8px,env(safe-area-inset-top),4dvh) 16px 8px;overflow:auto;box-sizing:border-box;color:#fff3d4;text-align:center;touch-action:manipulation';
 titre.htmlFor=champ.id='prenom-avva';titre.textContent=textes.prenom;
 champ.type='text';champ.maxLength=16;champ.autocomplete='given-name';champ.enterKeyHint='done';
 champ.style.cssText='border:2px solid #efbd65;background:#fff3d4;color:#492c21;box-sizing:border-box;flex:none;font:24px system-ui;text-align:center;width:min(100%,448px);height:64px;padding:8px 12px;border-radius:12px;touch-action:manipulation;user-select:text;-webkit-user-select:text';
 ok.textContent=textes.ok;ok.style.cssText='flex:none;min-height:46px;font:bold 18px system-ui;border:1px solid #efbd65;background:#103953;color:#fff3d4;padding:10px 32px;border-radius:24px';
 f.append(titre,champ,ok);document.body.appendChild(f);
 for(const type of ['keydown','keyup','touchstart','touchend','pointerdown','pointerup'])
  f.addEventListener(type,e=>e.stopPropagation());
 f.onsubmit=e=>{
  e.preventDefault();
  const nom=champ.value.trim().normalize('NFC');
  if(!/^[\\p{L}][\\p{L}\\p{M} ’'-]{0,15}$/u.test(nom)){titre.textContent=textes.erreur;champ.focus();return}
  envoyer(nom);
 };
 champ.focus();
 return {fin(){f.remove();delete window.miravvaPrenom;document.querySelector('canvas').focus()}};
}});void 0""",true)
	fermer=JavaScriptBridge.get_interface("miravvaPrenom").ouvrir(JSON.stringify(t),retour)

func fermer_champ():
	if fermer: fermer.fin()
	fermer=null
	retour=null
