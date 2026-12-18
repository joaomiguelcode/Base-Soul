let selectedOption = null;
let isClosing = false;
let participants = [];

window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (data.action === 'open') {
        isClosing = false;
        openModal();
    } else if (data.action === 'close') {
        const app = document.getElementById('app');
        app.classList.remove('show');
        selectedOption = null;
    } else if (data.action === 'participantResponse') {
        handleParticipantResponse(data);
    }
});

function handleParticipantResponse(data) {
    const addButton = document.querySelector('.btn-add');
    
    if (data.success && data.data) {
        participants.push({
            id: data.data.id,
            name: data.data.name
        });
        document.getElementById('participant-id').value = '';
        renderParticipantsList();
    }
    
    addButton.disabled = false;
    addButton.textContent = 'ADICIONAR';
}

function openModal() {
    const app = document.getElementById('app');
    app.classList.add('show');
    selectedOption = null;
    participants = [];
    document.getElementById('option-individual').classList.remove('selected');
    document.getElementById('option-group').classList.remove('selected');
    document.getElementById('group-section').classList.add('hidden');
    document.getElementById('participant-id').value = '';
    renderParticipantsList();
}

function closeModal() {
    if (isClosing) return;
    
    const app = document.getElementById('app');
    if (!app.classList.contains('show')) {
        return;
    }
    
    isClosing = true;
    app.classList.remove('show');
    selectedOption = null;
    
    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({})
    }).catch(() => {}).finally(() => {
        isClosing = false;
    });
}

function selectOption(option) {
    selectedOption = option;
    
    document.getElementById('option-individual').classList.remove('selected');
    document.getElementById('option-group').classList.remove('selected');
        
    document.getElementById(`option-${option}`).classList.add('selected');
    
    const groupSection = document.getElementById('group-section');
    if (option === 'group') {
        groupSection.classList.remove('hidden');
    } else {
        groupSection.classList.add('hidden');
    }
}

function addParticipant() {
    const idInput = document.getElementById('participant-id');
    const id = idInput.value.trim();

    if (!id) {
        return; 
    }
    
    if (isNaN(id) || id === '') {
        return; 
    }
    
    const participantId = parseInt(id);
    
    if (participants.find(p => p.id === participantId)) {
        return; 
    }
    
    const addButton = document.querySelector('.btn-add');
    addButton.disabled = true;
    addButton.textContent = 'ENVIANDO...';
    
    fetch(`https://${GetParentResourceName()}/requestParticipant`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ id: participantId })
    }).catch(() => {
        addButton.disabled = false;
        addButton.textContent = 'ADICIONAR';
    });
}

function removeParticipant(id) {
    const participant = participants.find(p => p.id === id);
    if (participant) {
        participants = participants.filter(p => p.id !== id);
        renderParticipantsList();
        
        fetch(`https://${GetParentResourceName()}/removeParticipant`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify({ id: id })
        }).catch(() => {});
    }
}

function renderParticipantsList() {
    const container = document.getElementById('participants-container');
    const countElement = document.getElementById('participants-count');
    
    countElement.textContent = participants.length;
    
    if (participants.length === 0) {
        container.innerHTML = '<p class="empty-message">Nenhum participante adicionado</p>';
        return;
    }
    
    container.innerHTML = participants.map(p => `
        <div class="participant-item">
            <div class="participant-info">
                <span class="participant-name">${p.name}</span>
                <span class="participant-id">ID: ${p.id}</span>
            </div>
            <button class="btn-remove" onclick="removeParticipant(${p.id})" title="Remover">✕</button>
        </div>
    `).join('');
}

function startRoute() {
    if (!selectedOption) {
        return;
    }
    
    if (selectedOption === 'group') {
        if (participants.length === 0) {
            return; 
        }
        
        const participantIds = participants.map(p => p.id);
        
        fetch(`https://${GetParentResourceName()}/startRoute`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify({
                type: 'group',
                participantIds: participantIds
            })
        });
    } else {
        fetch(`https://${GetParentResourceName()}/startRoute`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify({
                type: 'individual'
            })
        });
    }
    
    closeModal();
}

document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        const app = document.getElementById('app');
        if (app && app.classList.contains('show')) {
            closeModal();
        }
    }
    
    if (event.key === 'Enter' && selectedOption === 'group') {
        const idInput = document.getElementById('participant-id');
        if (document.activeElement === idInput) {
            addParticipant();
        }
    }
});

function GetParentResourceName() {
    try {
        if (typeof window.GetParentResourceName === 'function') {
            return window.GetParentResourceName();
        }
        return 'routes';
    } catch (e) {
        return 'routes';
    }
}

