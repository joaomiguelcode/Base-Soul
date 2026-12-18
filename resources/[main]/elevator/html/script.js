window.addEventListener('message', function(event) {
    const data = event.data;
    if (data.action === 'open') {
        const menu = document.getElementById('menu');
        const floorList = document.getElementById('floor-list');
        floorList.innerHTML = '';

        data.floors.forEach((floor, index) => {
            const li = document.createElement('li');
            li.textContent = floor.label;
            li.dataset.index = index + 1;
            li.addEventListener('click', () => {
                fetch(`https://${GetParentResourceName()}/selectFloor`, {
                    method: 'POST',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify({floor: li.dataset.index})
                }).then(resp => resp.json());
            });
            floorList.appendChild(li);
        });

        menu.classList.remove('hidden');
    } else if (data.action === 'close') {
        document.getElementById('menu').classList.add('hidden');
    }
});

document.getElementById('close-btn').addEventListener('click', () => {
    fetch(`https://${GetParentResourceName()}/closeMenu`, {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({})
    }).then(resp => resp.json());
});
