window.addEventListener('load', () => {
    const container = document.getElementById('container');
    const itemList = document.getElementById('item-list');
    const craftingPanel = document.getElementById('crafting-panel');
    const itemDetails = document.getElementById('item-details');
    const ingredientList = document.getElementById('ingredient-list');
    const craftButton = document.getElementById('craft-button');
    const amountInput = document.getElementById('amount-input');
    const btnMinus = document.getElementById('btn-minus');
    const btnPlus = document.getElementById('btn-plus');
    const progressContainer = document.getElementById('progress-container');
    const progressBarFill = document.getElementById('progress-bar-fill');
    const progressTimer = document.getElementById('progress-timer');
    const readyItemsPanel = document.getElementById('ready-items-panel');
    const readyItemsList = document.getElementById('ready-items-list');

    let currentItem = null;
    let playerInventory = [];
    let currentRecipes = [];
    let isCrafting = false;
    let craftingInterval;
    let currentMode = null;
    let readyItems = [];
    let currentCollectItem = null;

    const drugBenchModes = [
        'Droga01', 'Droga02', 'Droga03', 'Droga04', 
        'Droga05', 'Droga06', 'Droga07', 'Droga08',
        'Droga09', 'Droga10', 'Hpi01', 'Hpi02', 'BancadaDrogas'
    ];

    function isDrugBench() {
        return drugBenchModes.includes(currentMode);
    }

    async function post(action, data = {}) {
        try {
            const resourceName = window.GetParentResourceName ? window.GetParentResourceName() : 'crafting';
            const response = await fetch(`https://${resourceName}/${action}`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json; charset=UTF-8' },
                body: JSON.stringify(data),
            });
            if (!response.ok) { return null; }
            return await response.json();
        } catch (e) { return null; }
    }

    function formatTime(seconds) {
        const mins = Math.floor(seconds / 60);
        const secs = Math.floor(seconds % 60);
        return `${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;
    }

    async function loadReadyItems() {
        if (!currentMode) return;
        readyItems = await post('GetTableItems', { mode: currentMode });
        if (!readyItems) readyItems = [];
        renderReadyItems();
        if (readyItems.length === 0) {
            readyItemsPanel.classList.add('hidden');
        }
    }

    function showQuantityModal(item) {
        currentCollectItem = item;
        const modal = document.getElementById('quantity-modal');
        const modalImage = document.getElementById('modal-item-image');
        const modalName = document.getElementById('modal-item-name');
        const modalAvailable = document.getElementById('modal-available-amount');
        const modalAmountInput = document.getElementById('modal-amount-input');
        const modalBtnMinus = document.getElementById('modal-btn-minus');
        const modalBtnPlus = document.getElementById('modal-btn-plus');
        const modalBtnCancel = document.getElementById('modal-btn-cancel');
        const modalBtnConfirm = document.getElementById('modal-btn-confirm');

        modalImage.src = `http://images.soulrpgg.com.br/soulimages/newImages/${item.index}.png`;
        modalImage.onerror = function() {
            this.onerror = null;
            this.src = 'https://via.placeholder.com/50';
        };
        modalName.textContent = item.name;
        modalAvailable.textContent = item.amount;
        modalAmountInput.value = 1;
        modalAmountInput.max = item.amount;
        modalAmountInput.min = 1;

        updateModalButtons();

        modal.classList.remove('hidden');
    }

    function updateModalButtons() {
        if (!currentCollectItem) return;
        
        const modalAmountInput = document.getElementById('modal-amount-input');
        const modalBtnMinus = document.getElementById('modal-btn-minus');
        const modalBtnPlus = document.getElementById('modal-btn-plus');
        
        const currentAmount = parseInt(modalAmountInput.value) || 1;
        const maxAmount = currentCollectItem.amount;

        modalBtnMinus.disabled = currentAmount <= 1;
        modalBtnPlus.disabled = currentAmount >= maxAmount;
    }

    function closeQuantityModal() {
        const modal = document.getElementById('quantity-modal');
        modal.classList.add('hidden');
        currentCollectItem = null;
    }

    function renderReadyItems() {
        if (!readyItems || readyItems.length === 0) {
            readyItemsPanel.classList.add('hidden');
            return;
        }

        readyItemsPanel.classList.remove('hidden');
        readyItemsList.innerHTML = '';

        readyItems.forEach(item => {
            const itemDiv = document.createElement('div');
            itemDiv.className = 'ready-item';

            const itemImg = document.createElement('img');
            itemImg.src = `http://images.soulrpgg.com.br/soulimages/newImages/${item.index}.png`;
            itemImg.onerror = function() {
                this.onerror = null;
                this.src = 'https://via.placeholder.com/50';
            };

            const itemInfo = document.createElement('div');
            itemInfo.className = 'ready-item-info';

            const itemName = document.createElement('div');
            itemName.className = 'ready-item-name';
            itemName.textContent = item.name;

            const itemAmount = document.createElement('div');
            itemAmount.className = 'ready-item-amount';
            itemAmount.textContent = `${item.amount}x`;

            itemInfo.appendChild(itemName);
            itemInfo.appendChild(itemAmount);

            const collectBtn = document.createElement('button');
            collectBtn.className = 'collect-button';
            collectBtn.textContent = 'COLETAR';
            collectBtn.addEventListener('click', () => {
                showQuantityModal(item);
            });

            itemDiv.appendChild(itemImg);
            itemDiv.appendChild(itemInfo);
            itemDiv.appendChild(collectBtn);
            readyItemsList.appendChild(itemDiv);
        });
    }

    function renderItemList() {
        itemList.innerHTML = '';
        currentRecipes.forEach(recipe => {
            const li = document.createElement('li');
            if (currentItem && currentItem.key === recipe.key) {
                li.classList.add('active');
            }
            li.addEventListener('click', () => {
                if (!isCrafting) selectItemForCrafting(recipe);
            });
            
            const img = document.createElement('img');
            img.src = `http://images.soulrpgg.com.br/soulimages/newImages/${recipe.index}.png`;
            img.onerror = function() { 
                this.onerror = null;
                this.src = 'https://via.placeholder.com/40';
            };
            
            const itemInfo = document.createElement('div');
            itemInfo.className = 'item-info';
            
            const itemName = document.createElement('div');
            itemName.className = 'item-name';
            itemName.textContent = recipe.name;
            
            itemInfo.appendChild(itemName);
            
            const itemTime = document.createElement('div');
            itemTime.className = 'item-time';
            itemTime.textContent = formatTime(recipe.time);
            
            li.appendChild(img);
            li.appendChild(itemInfo);
            li.appendChild(itemTime);
            itemList.appendChild(li);
        });
    }

    function selectItemForCrafting(item) {
        if (currentItem && currentItem.key === item.key) return;
        currentItem = item;
        amountInput.value = 1;

        if (isDrugBench()) {
            amountInput.max = 300;
        } else {
            amountInput.removeAttribute('max');
        }
        
        renderItemList();
        
        const img = document.createElement('img');
        img.src = `http://images.soulrpgg.com.br/soulimages/newImages/${item.index}.png`;
        img.onerror = function() {
            this.onerror = null;
            this.src = 'https://via.placeholder.com/100';
        };
        
        const textWrapper = document.createElement('div');
        textWrapper.className = 'item-details-text-wrapper';
        
        const h3 = document.createElement('h3');
        h3.textContent = item.name;
        
        const p = document.createElement('p');
        p.textContent = item.description || 'Item fabricável.';
        
        const small = document.createElement('small');
        small.innerHTML = `Peso: ${item.weight.toFixed(2)} | Tipo: ${item.type}`;
        
        const timeP = document.createElement('p');
        const timeSmall = document.createElement('small');
        timeSmall.innerHTML = `Tempo Estimado: <span id="estimated-time">${formatTime(item.time)}</span>`;
        timeP.appendChild(timeSmall);
        
        textWrapper.appendChild(h3);
        textWrapper.appendChild(p);
        textWrapper.appendChild(small);
        textWrapper.appendChild(timeP);
        
        itemDetails.innerHTML = '';
        itemDetails.appendChild(img);
        itemDetails.appendChild(textWrapper);
        
        craftingPanel.classList.remove('hidden');
        updateIngredients();
    }

    function updateIngredients() {
        if (!currentItem) return;
        ingredientList.innerHTML = '';
        
        let hasAllIngredients = true;
        const craftAmount = parseInt(amountInput.value) || 1;

        if (!currentItem.recipeItems || currentItem.recipeItems.length === 0) {
            ingredientList.innerHTML = '<small style="opacity: 0.7;">Nenhum ingrediente necessário.</small>';
        } else {
            currentItem.recipeItems.forEach(ingredient => {
                const requiredIndex = ingredient.index.toLowerCase();
                const ownedItem = playerInventory.find(invItem => invItem.index === requiredIndex);
                const ownedAmount = ownedItem ? ownedItem.amount : 0;
                const requiredAmount = ingredient.amount * craftAmount;
                const hasEnough = ownedAmount >= requiredAmount;

                if (!hasEnough) {
                    hasAllIngredients = false;
                }

                const itemContainer = document.createElement('div');
                itemContainer.className = 'ingredient-item';

                const itemImage = document.createElement('img');
                const imageIndex = ingredient.imageIndex || ingredient.index;
                itemImage.src = `http://images.soulrpgg.com.br/soulimages/newImages/${imageIndex}.png`;
                itemImage.onerror = function() { 
                    this.onerror = null;
                    this.src = 'https://via.placeholder.com/50';
                };

                const amountDiv = document.createElement('div');
                amountDiv.className = 'ingredient-amount';
                if (!hasEnough) {
                    amountDiv.classList.add('missing');
                }
                amountDiv.textContent = `${requiredAmount}x`;

                const tooltipDiv = document.createElement('div');
                tooltipDiv.className = 'ingredient-tooltip';
                tooltipDiv.textContent = ingredient.name;

                itemContainer.appendChild(itemImage);
                itemContainer.appendChild(amountDiv);
                itemContainer.appendChild(tooltipDiv);
                ingredientList.appendChild(itemContainer);
            });
        }
        
        craftButton.disabled = !hasAllIngredients || isCrafting;
    }

    function updateEstimatedTime() {
        if (!currentItem) return;
        const craftAmount = parseInt(amountInput.value) || 1;
        const totalSeconds = currentItem.time * craftAmount;
        const estimatedTimeSpan = document.getElementById('estimated-time');
        if(estimatedTimeSpan) {
            estimatedTimeSpan.textContent = formatTime(totalSeconds);
        }
    }

    function setCraftingState(crafting) {
        isCrafting = crafting;
        const itemList = document.getElementById('item-list');
        const btnMinus = document.getElementById('btn-minus');
        const btnPlus = document.getElementById('btn-plus');
        const amountInput = document.getElementById('amount-input');
        
        if (crafting) {
            itemList.classList.add('disabled');
            btnMinus.disabled = true;
            btnPlus.disabled = true;
            amountInput.disabled = true;
            btnMinus.style.opacity = '0.5';
            btnMinus.style.cursor = 'not-allowed';
            btnPlus.style.opacity = '0.5';
            btnPlus.style.cursor = 'not-allowed';
            amountInput.style.opacity = '0.5';
        } else {
            itemList.classList.remove('disabled');
            btnMinus.disabled = false;
            btnPlus.disabled = false;
            amountInput.disabled = false;
            btnMinus.style.opacity = '1';
            btnMinus.style.cursor = 'pointer';
            btnPlus.style.opacity = '1';
            btnPlus.style.cursor = 'pointer';
            amountInput.style.opacity = '1';
        }
    }

    function showCraftingProgress(durationInSeconds) {
        setCraftingState(true);
        craftButton.classList.add('hidden');
        progressContainer.classList.remove('hidden');
        progressBarFill.style.transition = 'none';
        progressBarFill.style.width = '0%';
        let timeLeft = durationInSeconds;
        progressTimer.textContent = formatTime(timeLeft);
        setTimeout(() => {
            progressBarFill.style.transition = `width ${durationInSeconds}s linear`;
            progressBarFill.style.width = '100%';
        }, 100);
        if (craftingInterval) clearInterval(craftingInterval);
        craftingInterval = setInterval(() => {
            timeLeft--;
            progressTimer.textContent = formatTime(timeLeft);
            if (timeLeft <= 0) clearInterval(craftingInterval);
        }, 1000);
        setTimeout(async () => {
            clearInterval(craftingInterval);
            progressBarFill.classList.add('craft-complete');
            setTimeout(async () => {
                setCraftingState(false);
                progressContainer.classList.add('hidden');
                craftButton.classList.remove('hidden');
                progressBarFill.classList.remove('craft-complete');
                playerInventory = await post('Owned');
                if (!playerInventory) playerInventory = [];
                await loadReadyItems();
                updateIngredients();
                if (readyItems && readyItems.length > 0) {
                    readyItemsPanel.classList.remove('hidden');
                }
            }, 500);
        }, durationInSeconds * 1000);
    }

    window.addEventListener('message', async (event) => {
        const { action, data, mode, craftData, activeCraft } = event.data;
        if (action === 'OpenCraft') {
            container.classList.remove('hidden');
            currentItem = null;
            currentRecipes = data;
            currentMode = mode || null;
            playerInventory = await post('Owned');
            if (!playerInventory) playerInventory = [];
            await loadReadyItems();
            renderItemList();
            craftingPanel.classList.add('hidden');
            
            if (activeCraft && activeCraft.timeRemaining > 0) {
                const craftingItem = currentRecipes.find(recipe => recipe.key === activeCraft.key);
                
                if (craftingItem) {
                    selectItemForCrafting(craftingItem);
                    amountInput.value = activeCraft.amount;
                    updateIngredients();
                }
                
                setTimeout(() => {
                    setCraftingState(true);
                    const totalTime = activeCraft.totalTime;
                    const elapsedTime = totalTime - activeCraft.timeRemaining;
                    const remainingTime = activeCraft.timeRemaining;
                    
                    craftButton.classList.add('hidden');
                    progressContainer.classList.remove('hidden');
                    const progressPercent = (elapsedTime / totalTime) * 100;
                    progressBarFill.style.transition = 'none';
                    progressBarFill.style.width = progressPercent + '%';
                    
                    setTimeout(() => {
                        progressBarFill.style.transition = `width ${remainingTime}s linear`;
                        progressBarFill.style.width = '100%';
                    }, 100);
                    
                    if (craftingInterval) clearInterval(craftingInterval);
                    let timeLeft = remainingTime;
                    progressTimer.textContent = formatTime(timeLeft);
                    craftingInterval = setInterval(() => {
                        timeLeft--;
                        progressTimer.textContent = formatTime(timeLeft);
                        if (timeLeft <= 0) {
                            clearInterval(craftingInterval);
                            setCraftingState(false);
                            progressContainer.classList.add('hidden');
                            craftButton.classList.remove('hidden');
                            progressBarFill.classList.remove('craft-complete');
                            loadReadyItems();
                            updateIngredients();
                        }
                    }, 1000);
                }, 50);
            } else {
                setCraftingState(false);
            }
        } else if (action === 'UpdateTable') {
            await loadReadyItems();
        } else if (action === 'SyncCraftingState') {
            if (craftData && craftData.timeRemaining > 0) {
                setCraftingState(true);
                const totalTime = craftData.totalTime;
                const elapsedTime = totalTime - craftData.timeRemaining;
                const remainingTime = craftData.timeRemaining;
                
                if (currentItem) {
                    craftingPanel.classList.remove('hidden');
                }
                
                craftButton.classList.add('hidden');
                progressContainer.classList.remove('hidden');
                const progressPercent = (elapsedTime / totalTime) * 100;
                progressBarFill.style.transition = 'none';
                progressBarFill.style.width = progressPercent + '%';
                
                setTimeout(() => {
                    progressBarFill.style.transition = `width ${remainingTime}s linear`;
                    progressBarFill.style.width = '100%';
                }, 100);
                
                if (craftingInterval) clearInterval(craftingInterval);
                let timeLeft = remainingTime;
                progressTimer.textContent = formatTime(timeLeft);
                craftingInterval = setInterval(() => {
                    timeLeft--;
                    progressTimer.textContent = formatTime(timeLeft);
                    if (timeLeft <= 0) {
                        clearInterval(craftingInterval);
                        setCraftingState(false);
                        progressContainer.classList.add('hidden');
                        craftButton.classList.remove('hidden');
                        progressBarFill.classList.remove('craft-complete');
                        loadReadyItems();
                        updateIngredients();
                    }
                }, 1000);
            } else {
                setCraftingState(false);
            }
        } else if (action === 'ForceClosed') {
            container.classList.add('hidden');
            setCraftingState(false);
        }
    });

    function closeNui() {
        container.classList.add('hidden');
        post('Close');
    }

    btnMinus.addEventListener('click', () => { 
        if (!isCrafting) { 
            let amount = parseInt(amountInput.value) || 1; 
            if (amount > 1) { 
                amountInput.value = amount - 1; 
                updateIngredients(); 
                updateEstimatedTime(); 
            } 
        }
    });
    
    btnPlus.addEventListener('click', () => { 
        if (!isCrafting) { 
            let amount = parseInt(amountInput.value) || 1;
            if (isDrugBench()) {
                if (amount < 300) { 
                    amountInput.value = amount + 1; 
                    updateIngredients(); 
                    updateEstimatedTime(); 
                }
            } else {
                amountInput.value = amount + 1; 
                updateIngredients(); 
                updateEstimatedTime();
            }
        }
    });
    
    amountInput.addEventListener('input', () => { 
        if (isDrugBench()) {
            let value = parseInt(amountInput.value) || 1;
            if (value > 300) {
                amountInput.value = 300;
                value = 300;
            }
            if (value < 1) {
                amountInput.value = 1;
                value = 1;
            }
        }
        
        updateIngredients(); 
        updateEstimatedTime(); 
    });

    craftButton.addEventListener('click', async () => {
        if (!currentItem || craftButton.disabled || isCrafting) return;
        
        let craftAmount = parseInt(amountInput.value) || 1;

        if (isDrugBench()) {
            if (craftAmount > 300) {
                await post('ShowNotification', { type: 'negado', message: 'Você não pode produzir mais de 300 itens por vez na bancada de drogas.', time: 5000 });
                craftAmount = 300;
                amountInput.value = 300;
                updateIngredients();
                updateEstimatedTime();
                return;
            }
            if (craftAmount < 1) {
                craftAmount = 1;
                amountInput.value = 1;
            }
        }
        
        const totalTimeToCraft = currentItem.time * craftAmount;
        post('Crafting', { id: currentItem.id, key: currentItem.key, amount: craftAmount, time: currentItem.time });
        showCraftingProgress(totalTimeToCraft);
    });

    document.addEventListener('keydown', (e) => { 
        if (e.key === 'Escape') {
            const modal = document.getElementById('quantity-modal');
            if (!modal.classList.contains('hidden')) {
                closeQuantityModal();
            } else {
                closeNui();
            }
        } 
    });

    // Event listeners do modal
    const modalAmountInput = document.getElementById('modal-amount-input');
    const modalBtnMinus = document.getElementById('modal-btn-minus');
    const modalBtnPlus = document.getElementById('modal-btn-plus');
    const modalBtnCancel = document.getElementById('modal-btn-cancel');
    const modalBtnConfirm = document.getElementById('modal-btn-confirm');

    modalBtnMinus.addEventListener('click', () => {
        if (!currentCollectItem) return;
        let amount = parseInt(modalAmountInput.value) || 1;
        if (amount > 1) {
            modalAmountInput.value = amount - 1;
            updateModalButtons();
        }
    });

    modalBtnPlus.addEventListener('click', () => {
        if (!currentCollectItem) return;
        let amount = parseInt(modalAmountInput.value) || 1;
        if (amount < currentCollectItem.amount) {
            modalAmountInput.value = amount + 1;
            updateModalButtons();
        }
    });

    modalAmountInput.addEventListener('keydown', (e) => {
        if ([8, 9, 27, 13, 46, 37, 38, 39, 40].indexOf(e.keyCode) !== -1 ||
            (e.keyCode === 65 && e.ctrlKey === true) ||
            (e.keyCode === 67 && e.ctrlKey === true) ||
            (e.keyCode === 86 && e.ctrlKey === true) ||
            (e.keyCode === 88 && e.ctrlKey === true)) {
            return;
        }
        if ((e.shiftKey || (e.keyCode < 48 || e.keyCode > 57)) && (e.keyCode < 96 || e.keyCode > 105)) {
            e.preventDefault();
        }
    });

    modalAmountInput.addEventListener('paste', (e) => {
        e.preventDefault();
        const paste = (e.clipboardData || window.clipboardData).getData('text');
        const numericValue = paste.replace(/[^0-9]/g, '');
        if (numericValue) {
            modalAmountInput.value = numericValue;
            modalAmountInput.dispatchEvent(new Event('input'));
        }
    });

    modalAmountInput.addEventListener('input', () => {
        if (!currentCollectItem) return;
        
        let value = modalAmountInput.value.replace(/[^0-9]/g, '');
        
        if (!value || value === '') {
            value = '1';
        }
        
        value = parseInt(value) || 1;
        const maxAmount = currentCollectItem.amount;
        
        if (value > maxAmount) {
            modalAmountInput.value = maxAmount;
            value = maxAmount;
        }
        if (value < 1) {
            modalAmountInput.value = 1;
            value = 1;
        } else {
            modalAmountInput.value = value;
        }
        
        updateModalButtons();
    });

    modalBtnCancel.addEventListener('click', () => {
        closeQuantityModal();
    });

    modalBtnConfirm.addEventListener('click', async () => {
        if (!currentCollectItem) return;
        
        let amount = modalAmountInput.value.toString().replace(/[^0-9]/g, '');
        if (!amount || amount === '') {
            amount = '1';
        }
        amount = parseInt(amount) || 1;
        
        const maxAmount = currentCollectItem.amount;
        
        if (isNaN(amount) || amount < 1 || amount > maxAmount) {
            await post('ShowNotification', { 
                type: 'negado', 
                message: 'Quantidade inválida.', 
                time: 3000 
            });
            if (amount < 1) {
                modalAmountInput.value = 1;
            } else if (amount > maxAmount) {
                modalAmountInput.value = maxAmount;
            }
            updateModalButtons();
            return;
        }

        const success = await post('CollectItem', { 
            mode: currentMode, 
            itemKey: currentCollectItem.key,
            amount: amount
        });
        
        if (success) {
            closeQuantityModal();
            await loadReadyItems();
            playerInventory = await post('Owned');
            if (!playerInventory) playerInventory = [];
            updateIngredients();
        }
    });
});