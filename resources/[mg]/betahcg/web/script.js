const root = document.getElementById('root');
const nomeEl = document.getElementById('nome');
const idadeEl = document.getElementById('idade');
const documentoEl = document.getElementById('documento');
const resultadoEl = document.getElementById('resultado');
const btnFechar = document.getElementById('fechar');

function open(data) {
	nomeEl.textContent = data.name || '—';
	idadeEl.textContent = data.age || '—';
	documentoEl.textContent = data.document || '—';
	resultadoEl.textContent = 'Resultado: ' + (data.result || '—');
	root.classList.remove('hidden');
}

function close() {
	root.classList.add('hidden');
	fetch('https://' + GetParentResourceName() + '/close', { method: 'POST', body: JSON.stringify({}) }).catch(function() {});
}

btnFechar.addEventListener('click', close);
document.querySelector('.overlay').addEventListener('click', close);

window.addEventListener('message', function(event) {
	var d = event.data;
	if (d.action === 'open') {
		open(d);
	}
});
