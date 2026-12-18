let currentTab = 0;
let currentConfigStr = '';
let configLimits = null;

function switchTab(index) {
    const tabs = document.querySelectorAll('.tabs button');
    const contents = document.querySelectorAll('.tab-content');
    
    tabs.forEach((tab, i) => {
        tab.classList.toggle('active', i === index);
    });
    
    contents.forEach((content, i) => {
        content.classList.toggle('active', i === index);
    });
    
    currentTab = index;
}

function updateSlider(name, value) {
    document.getElementById(`val-${name}`).textContent = parseFloat(value).toFixed(2);
}

function applyLimitsToUI(limits) {
    if (!limits) return;
    
    configLimits = limits;
    
    Object.keys(limits).forEach(key => {
        const slider = document.getElementById(key);
        if (slider) {
            slider.min = limits[key].min;
            slider.max = limits[key].max;
            slider.value = limits[key].default;
            updateSlider(key, limits[key].default);
        }
    });
}

function getConfig() {
    return {
        motorForce: parseFloat(document.getElementById('motorForce').value),
        curveForce: parseFloat(document.getElementById('curveForce').value),
        brakeForce: parseFloat(document.getElementById('brakeForce').value),
        lowTraction: parseFloat(document.getElementById('lowTraction').value),
        frontTraction: parseFloat(document.getElementById('frontTraction').value),
        upshiftSpeed: parseFloat(document.getElementById('upshiftSpeed').value),
        downshiftSpeed: parseFloat(document.getElementById('downshiftSpeed').value)
    };
}

function setConfig(config) {
    document.getElementById('motorForce').value = config.motorForce;
    document.getElementById('curveForce').value = config.curveForce;
    document.getElementById('brakeForce').value = config.brakeForce;
    document.getElementById('lowTraction').value = config.lowTraction;
    document.getElementById('frontTraction').value = config.frontTraction;
    document.getElementById('upshiftSpeed').value = config.upshiftSpeed;
    document.getElementById('downshiftSpeed').value = config.downshiftSpeed;
    
    updateSlider('motorForce', config.motorForce);
    updateSlider('curveForce', config.curveForce);
    updateSlider('brakeForce', config.brakeForce);
    updateSlider('lowTraction', config.lowTraction);
    updateSlider('frontTraction', config.frontTraction);
    updateSlider('upshiftSpeed', config.upshiftSpeed);
    updateSlider('downshiftSpeed', config.downshiftSpeed);
}

function closePanel() {
    document.getElementById('app').classList.remove('show');
    
    fetch(`https://${GetParentResourceName()}/togglemenu`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' }
    });
}

function applyConfig() {
    fetch(`https://${GetParentResourceName()}/save`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(getConfig())
    });
}

function resetConfig() {
    fetch(`https://${GetParentResourceName()}/default`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' }
    });
}

function generateCode() {
    fetch(`https://${GetParentResourceName()}/generateCode`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(getConfig())
    }).then(resp => resp.json()).then(data => {
        document.getElementById('generatedCode').textContent = data.code;
        document.getElementById('configStr').value = data.configStr;
        currentConfigStr = data.configStr;
        document.getElementById('codeDisplay').style.display = 'block';
    });
}

function copyCode() {
    const code = document.getElementById('generatedCode').textContent;
    const fullCode = code + '|' + currentConfigStr;
    
    const tempInput = document.createElement('input');
    tempInput.value = fullCode;
    document.body.appendChild(tempInput);
    tempInput.select();
    document.execCommand('copy');
    document.body.removeChild(tempInput);
}

function importCode() {
    const fullCode = document.getElementById('importCode').value.trim();
    if (!fullCode) return;
    
    const parts = fullCode.split('|');
    if (parts.length !== 2) return;
    
    fetch(`https://${GetParentResourceName()}/importCode`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ 
            code: parts[0],
            configStr: parts[1]
        })
    });
    
    document.getElementById('importCode').value = '';
}

window.addEventListener('message', (event) => {
    const data = event.data;
    
    if (data.type === 'togglemenu') {
        if (data.state) {
            document.getElementById('app').classList.add('show');
            
            if (data.limits) {
                applyLimitsToUI(data.limits);
            }
            
            if (data.data) {
                setConfig(data.data);
            }
        } else {
            document.getElementById('app').classList.remove('show');
        }
    } else if (data.type === 'setDefault') {
        if (data.data) {
            setConfig(data.data);
        }
    } else if (data.type === 'importConfig') {
        if (data.data) {
            setConfig(data.data);
        }
    }
});

document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        const app = document.getElementById('app');
        if (app.classList.contains('show')) {
            closePanel();
        }
    }
});