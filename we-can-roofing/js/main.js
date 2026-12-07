document.querySelectorAll('[data-menu]').forEach(function(b){b.addEventListener('click',function(){var n=document.getElementById(b.getAttribute('data-menu'));var o=n.classList.toggle('open');b.setAttribute('aria-expanded',o)})});
document.querySelectorAll('form[data-demo]').forEach(function(f){f.addEventListener('submit',function(e){e.preventDefault();var s=f.querySelector('[role=status]');s.textContent='This is a demo form, so nothing was sent. On the live site, requests go straight to '+f.getAttribute('data-demo')+'.';})});

var rg=document.querySelector('.ba+input');if(rg)rg.addEventListener('input',function(){rg.previousElementSibling.style.setProperty('--x',rg.value+'%')});
