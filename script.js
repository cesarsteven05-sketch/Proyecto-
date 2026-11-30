let bolsa = [];
let pedidos = JSON.parse(localStorage.getItem('pedidos') || '[]');
let usuarios = JSON.parse(localStorage.getItem('usuarios') || '[]');
let intentos = 3;
let usuarioActual = null;
function actualizarLogo() {
  var logo = document.getElementById('logo-esquina');
  if (!logo) return;
  var enLogin = document.getElementById('pantalla-login').classList.contains('activa');
  var enRegistro = document.getElementById('pantalla-registro').classList.contains('activa');
  if (!enLogin && !enRegistro) logo.classList.add('visible'); else logo.classList.remove('visible');
}
function irA(pantalla) {
  document.querySelectorAll('.pantalla').forEach(function(p){ p.classList.remove('activa'); });
  document.getElementById('pantalla-' + pantalla).classList.add('activa');
  var logueado = (pantalla !== 'login' && pantalla !== 'registro');
  document.getElementById('barra-abajo').style.display = logueado ? 'flex' : 'none';
  document.getElementById('btn-flotante').style.display = logueado ? 'block' : 'none';
  var bolsaHeader = document.getElementById('bolsa-header');
  if (bolsaHeader) { if (logueado) bolsaHeader.classList.remove('oculto'); else bolsaHeader.classList.add('oculto'); }
  actualizarLogo(); window.scrollTo(0,0);
}
function iniciarSesion() {
  var correo = document.getElementById('login-correo').value.trim().toLowerCase();
  var clave = document.getElementById('login-clave').value;
  var user = usuarios.find(function(u){ return u.correo===correo && u.clave===clave; });
  if (user) {
    usuarioActual = user;
    document.getElementById('nombre-usuario').textContent = user.nombre.split(' ')[0];
    document.getElementById('aviso-login').style.display='none';
    document.getElementById('aviso-intentos').style.display='none';
    intentos=3; document.getElementById('intentos-restantes').textContent=intentos;
    document.getElementById('btn-login').disabled=false; irA('inicio');
  } else {
    intentos--; document.getElementById('intentos-restantes').textContent=intentos;
    document.getElementById('aviso-login').style.display='block';
    if (intentos<=0){ document.getElementById('aviso-intentos').textContent='❗ Te quedaste sin intentos. Recupera tu contraseña.'; document.getElementById('aviso-intentos').style.display='block'; document.getElementById('btn-login').disabled=true; }
  }
}
function registrar() {
  var nombre=document.getElementById('reg-nombre').value.trim();
  var correo=document.getElementById('reg-correo').value.trim().toLowerCase();
  var clave=document.getElementById('reg-clave').value;
  if(!nombre||!correo||!clave){ document.getElementById('aviso-registro').style.display='block'; return; }
  var existe=usuarios.find(function(u){ return u.correo===correo; });
  if(existe){ document.getElementById('aviso-registro').textContent='❗ Ese correo ya está registrado'; document.getElementById('aviso-registro').style.display='block'; return; }
  usuarios.push({nombre:nombre,correo:correo,clave:clave}); localStorage.setItem('usuarios',JSON.stringify(usuarios));
  usuarioActual={nombre:nombre,correo:correo,clave:clave};
  document.getElementById('nombre-usuario').textContent=nombre.split(' ')[0];
  document.getElementById('aviso-registro').style.display='none'; irA('inicio');
}
function cerrarSesion() {
  usuarioActual=null; var logo=document.getElementById('logo-esquina'); if(logo) logo.classList.remove('visible');
  document.getElementById('login-correo').value=''; document.getElementById('login-clave').value='';
  intentos=3; document.getElementById('intentos-restantes').textContent=intentos;
  document.getElementById('btn-login').disabled=false;
  document.getElementById('aviso-login').style.display='none'; document.getElementById('aviso-intentos').style.display='none'; irA('login');
}
function abrirRecuperar(){ document.getElementById('modal-recuperar').classList.add('abierto'); }
function cerrarRecuperar(){ document.getElementById('modal-recuperar').classList.remove('abierto'); document.getElementById('aviso-recuperar').style.display='none'; }
function recuperarContrasena(){
  var correo=document.getElementById('rec-correo').value.trim().toLowerCase();
  var nueva=document.getElementById('rec-nueva-clave').value;
  var aviso=document.getElementById('aviso-recuperar');
  var user=usuarios.find(function(u){ return u.correo===correo; });
  if(!user||!nueva){ aviso.textContent='❗ Correo no encontrado o contraseña vacía'; aviso.style.display='block'; return; }
  user.clave=nueva; localStorage.setItem('usuarios',JSON.stringify(usuarios));
  aviso.textContent='✅ Contraseña cambiada. Ya puedes entrar.'; aviso.style.display='block';
  intentos=3; document.getElementById('intentos-restantes').textContent=intentos; document.getElementById('btn-login').disabled=false;
  setTimeout(function(){ cerrarRecuperar(); irA('login'); },1200);
}
function filtrarCategoria(cat){
  document.querySelectorAll('.chip').forEach(function(c){ c.classList.toggle('activo', c.dataset.filtro===cat); });
  var hay=false;
  document.querySelectorAll('.seccion-cat').forEach(function(s){ var mostrar=(cat==='todos'||s.dataset.seccion===cat); s.style.display=mostrar?'block':'none'; if(mostrar) hay=true; });
  document.getElementById('sin-resultados').style.display=hay?'none':'block';
  document.getElementById('texto-resultados').textContent=cat==='todos'?'Mostrando todos los productos':'Mostrando: '+cat;
}
function buscarProducto(){
  var texto=document.getElementById('buscador').value.toLowerCase();
  document.querySelectorAll('.producto').forEach(function(p){ var nombre=p.querySelector('h3').textContent.toLowerCase(); p.style.display=nombre.includes(texto)?'block':'none'; });
  document.querySelectorAll('.seccion-cat').forEach(function(s){ s.style.display='block'; });
}
function formato(n){ return '$ '+n.toLocaleString('es-CO')+' COP'; }
function agregar(precio,nombre,img){
  var existe=bolsa.find(function(i){ return i.nombre===nombre; });
  if(existe) existe.cantidad++; else bolsa.push({precio:precio,nombre:nombre,img:img,cantidad:1});
  actualizarBolsa(); abrirBolsa();
}
function actualizarBolsa(){
  var total=bolsa.reduce(function(s,i){ return s+i.precio*i.cantidad; },0);
  var cant=bolsa.reduce(function(s,i){ return s+i.cantidad; },0);
  document.getElementById('contador-bolsa').textContent=cant;
  document.getElementById('total-bolsa').textContent=formato(total);
  document.getElementById('btn-flotante').textContent='🛍️ Ver bolsa · '+formato(total)+' →';
  var lista=document.getElementById('lista-bolsa');
  if(bolsa.length===0){ lista.innerHTML='<p class="sub">Tu bolsa está vacía. Dale + a un producto.</p>'; return; }
  lista.innerHTML=bolsa.map(function(item,idx){ return '<div class="item-bolsa"><div class="thumb"><img src="'+item.img+'"></div><div style="flex:1"><b>'+item.nombre+'</b><br><span>'+formato(item.precio)+' x '+item.cantidad+'</span></div><button class="btn-eliminar" onclick="eliminarDeBolsa('+idx+')">X</button></div>'; }).join('');
}
function eliminarDeBolsa(idx){ bolsa.splice(idx,1); actualizarBolsa(); }
function abrirBolsa(){ document.getElementById('modal-bolsa').classList.add('abierto'); }
function cerrarBolsa(){ document.getElementById('modal-bolsa').classList.remove('abierto'); }
function validarEntrega(){
  var nombre=document.getElementById('nombre').value.trim();
  var telefono=document.getElementById('telefono').value.trim();
  var direccion=document.getElementById('direccion').value.trim();
  if(!nombre||!telefono||!direccion){ document.getElementById('aviso-campo').classList.add('mostrar'); setTimeout(function(){ document.getElementById('aviso-campo').classList.remove('mostrar'); },2500); return; }
  if(bolsa.length===0){ alert('Tu bolsa está vacía'); irA('catalogo'); return; }
  var numero=1000+pedidos.length+1;
  var total=bolsa.reduce(function(s,i){ return s+i.precio*i.cantidad; },0);
  var fecha=new Date().toLocaleDateString('es-CO',{day:'numeric',month:'long',year:'numeric'});
  var pedido={numero:numero,fecha:fecha,cliente:nombre,telefono:telefono,direccion:direccion,correo:usuarioActual?usuarioActual.correo:'',productos:bolsa.map(function(i){ return {precio:i.precio,nombre:i.nombre,img:i.img,cantidad:i.cantidad}; }),total:total};
  pedidos.unshift(pedido); localStorage.setItem('pedidos',JSON.stringify(pedidos));
  document.getElementById('fact-numero').textContent='Pedido #'+numero;
  document.getElementById('fact-fecha').textContent=fecha;
  document.getElementById('fact-cliente').textContent=nombre;
  document.getElementById('fact-telefono').textContent=telefono;
  document.getElementById('fact-direccion').textContent=direccion;
  document.getElementById('fact-correo').textContent=pedido.correo;
  document.getElementById('fact-productos').innerHTML=pedido.productos.map(function(p){ return '<p class="fila"><span>'+p.nombre+' x '+p.cantidad+'</span><b>'+formato(p.precio*p.cantidad)+'</b></p>'; }).join('');
  document.getElementById('fact-subtotal').textContent=formato(total);
  document.getElementById('fact-total').textContent=formato(total);
  bolsa=[]; actualizarBolsa(); irA('factura');
}
function mostrarPedidos(){
  irA('pedidos'); var lista=document.getElementById('lista-pedidos'); var vacio=document.getElementById('sin-pedidos');
  document.getElementById('detalle-pedido').style.display='none';
  if(pedidos.length===0){ lista.innerHTML=''; vacio.style.display='block'; return; }
  vacio.style.display='none';
  lista.innerHTML=pedidos.map(function(p,idx){ return '<div class="factura" style="display:block; cursor:pointer;" onclick="verDetallePedido('+idx+')"><p><b>Pedido #'+p.numero+'</b> • '+p.fecha+'</p><p class="gris-pequeno">'+p.productos.length+' producto(s) • '+formato(p.total)+'</p><p>✅ Pedido confirmado - En camino 🚚</p><p class="link">Ver factura →</p></div>'; }).join('');
}
function verDetallePedido(idx){
  var p=pedidos[idx]; document.getElementById('sin-pedidos').style.display='none';
  var detalle=document.getElementById('detalle-pedido'); detalle.style.display='block';
  document.getElementById('det-numero').textContent='Pedido #'+p.numero;
  document.getElementById('det-fecha').textContent=p.fecha;
  document.getElementById('det-cliente').textContent=p.cliente;
  document.getElementById('det-telefono').textContent=p.telefono;
  document.getElementById('det-direccion').textContent=p.direccion;
  document.getElementById('det-productos').innerHTML=p.productos.map(function(pr){ return '<p class="fila"><span>'+pr.nombre+' x '+pr.cantidad+'</span><b>'+formato(pr.precio*pr.cantidad)+'</b></p>'; }).join('');
  document.getElementById('det-total').textContent=formato(p.total);
}
function cerrarDetallePedido(){ document.getElementById('detalle-pedido').style.display='none'; }
document.addEventListener('DOMContentLoaded', function(){
  document.getElementById('barra-abajo').style.display='none';
  document.getElementById('btn-flotante').style.display='none';
  var bolsaHeader=document.getElementById('bolsa-header'); if(bolsaHeader) bolsaHeader.classList.add('oculto');
  var logo=document.getElementById('logo-esquina'); if(logo) logo.classList.remove('visible');
  actualizarLogo(); actualizarBolsa();
});
document.addEventListener('click', function(e){ if(e.target.id==='modal-bolsa') cerrarBolsa(); if(e.target.id==='modal-recuperar') cerrarRecuperar(); });