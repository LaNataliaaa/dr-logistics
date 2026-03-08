(function () {
    const dashboard = document.getElementById('dashboard');
    const closeBtn = document.getElementById('closeBtn');
    let currentData = null;

    // Status labels in Spanish
    const statusLabels = {
        pending: 'Pendiente',
        active: 'Activo',
        completed: 'Completado',
        failed: 'Fallido',
    };

    const typeLabels = {
        creacion: 'Creación',
        deposito: 'Depósito',
        retiro: 'Retiro',
        mejora: 'Mejora',
        compra_vehiculo: 'Compra Vehículo',
        venta_vehiculo: 'Venta Vehículo',
        reparacion: 'Reparación',
        combustible: 'Combustible',
        contrato_completado: 'Contrato',
        contrato_fallido: 'Contrato Fallido',
        territorio: 'Territorio',
        disputa_territorio: 'Disputa',
    };

    const cargoLabels = {
        general: 'General',
        perishable: 'Perecederos',
        fragile: 'Frágil',
        hazardous: 'Peligrosa',
        luxury: 'Lujo',
    };

    // NUI message handler
    window.addEventListener('message', function (event) {
        const msg = event.data;
        if (msg.action === 'openDashboard') {
            currentData = msg.data;
            renderDashboard(currentData);
            dashboard.classList.remove('hidden');
        } else if (msg.action === 'closeDashboard') {
            dashboard.classList.add('hidden');
        }
    });

    // Close button
    closeBtn.addEventListener('click', function () {
        closeDashboard();
    });

    // Escape key
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            closeDashboard();
        }
    });

    function closeDashboard() {
        dashboard.classList.add('hidden');
        fetch('https://dr-logistics/closeDashboard', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({}),
        });
    }

    // Tab switching
    document.querySelectorAll('.tab').forEach(function (tab) {
        tab.addEventListener('click', function () {
            document.querySelectorAll('.tab').forEach(function (t) { t.classList.remove('active'); });
            document.querySelectorAll('.tab-content').forEach(function (c) { c.classList.remove('active'); });
            tab.classList.add('active');
            var target = tab.getAttribute('data-tab');
            document.getElementById('tab-' + target).classList.add('active');
        });
    });

    function renderDashboard(data) {
        if (!data || !data.company) return;

        var company = data.company;

        // Header
        document.getElementById('companyName').textContent = company.name;
        document.getElementById('levelBadge').textContent = 'Nv. ' + company.level;

        // Stats
        document.getElementById('reputation').textContent = company.reputation || 0;
        document.getElementById('vaultBalance').textContent = '$' + formatNumber(company.money_vault || 0);
        document.getElementById('fleetCount').textContent = (data.vehicles || []).length;
        document.getElementById('territoryCount').textContent = (data.territories || []).length;

        // Contracts table
        renderContracts(data.contracts || []);

        // Fleet grid
        renderFleet(data.vehicles || []);

        // Territories
        renderTerritories(data.territories || []);

        // Transactions
        renderTransactions(data.transactions || []);
    }

    function renderContracts(contracts) {
        var tbody = document.getElementById('contractsTable');
        tbody.innerHTML = '';

        if (contracts.length === 0) {
            tbody.innerHTML = '<tr><td colspan="5" style="text-align:center;color:#7a8fa5;">Sin contratos</td></tr>';
            return;
        }

        contracts.forEach(function (c) {
            var tr = document.createElement('tr');
            var statusClass = 'status-' + (c.status || 'pending');
            tr.innerHTML =
                '<td>' + escapeHtml(c.client_name) + '</td>' +
                '<td>' + (cargoLabels[c.cargo_type] || c.cargo_type) + '</td>' +
                '<td>' + c.cargo_quantity + '</td>' +
                '<td>$' + formatNumber(c.reward) + '</td>' +
                '<td><span class="status ' + statusClass + '">' + (statusLabels[c.status] || c.status) + '</span></td>';
            tbody.appendChild(tr);
        });
    }

    function renderFleet(vehicles) {
        var grid = document.getElementById('fleetGrid');
        grid.innerHTML = '';

        if (vehicles.length === 0) {
            grid.innerHTML = '<p style="color:#7a8fa5;text-align:center;">Sin vehículos en la flota</p>';
            return;
        }

        vehicles.forEach(function (v) {
            var card = document.createElement('div');
            card.className = 'fleet-card';
            var available = v.is_available == 1;

            card.innerHTML =
                '<div class="fleet-card-header">' +
                    '<h3>' + escapeHtml(v.model.charAt(0).toUpperCase() + v.model.slice(1)) + '</h3>' +
                    '<span class="plate">' + escapeHtml(v.plate) + '</span>' +
                '</div>' +
                '<div class="fleet-bar">' +
                    '<div class="fleet-bar-label"><span>Estado</span><span>' + v.condition + '%</span></div>' +
                    '<div class="fleet-bar-track"><div class="fleet-bar-fill bar-condition" style="width:' + v.condition + '%"></div></div>' +
                '</div>' +
                '<div class="fleet-bar">' +
                    '<div class="fleet-bar-label"><span>Combustible</span><span>' + v.fuel + '%</span></div>' +
                    '<div class="fleet-bar-track"><div class="fleet-bar-fill bar-fuel" style="width:' + v.fuel + '%"></div></div>' +
                '</div>' +
                '<span class="fleet-available ' + (available ? 'yes' : 'no') + '">' +
                    (available ? '● Disponible' : '● En uso') +
                '</span>';

            grid.appendChild(card);
        });
    }

    function renderTerritories(territories) {
        var list = document.getElementById('territoriesList');
        list.innerHTML = '';

        if (territories.length === 0) {
            list.innerHTML = '<p style="color:#7a8fa5;text-align:center;">No controlas ningún territorio</p>';
            return;
        }

        territories.forEach(function (t) {
            var card = document.createElement('div');
            var cardClass = 'territory-card';
            var statusText = '';

            if (t.contested == 1) {
                cardClass += ' contested';
                statusText = '<span class="territory-status" style="color:#ff6b6b;">⚔️ En disputa</span>';
            } else {
                cardClass += ' owned';
                statusText = '<span class="territory-status" style="color:#00c853;">✓ Bajo tu control</span>';
            }

            card.className = cardClass;
            card.innerHTML =
                '<h3>' + escapeHtml(t.zone_name) + '</h3>' +
                '<p>Radio: ' + t.radius + 'm</p>' +
                statusText;
            list.appendChild(card);
        });
    }

    function renderTransactions(transactions) {
        var tbody = document.getElementById('transactionsTable');
        tbody.innerHTML = '';

        if (transactions.length === 0) {
            tbody.innerHTML = '<tr><td colspan="4" style="text-align:center;color:#7a8fa5;">Sin transacciones</td></tr>';
            return;
        }

        transactions.forEach(function (t) {
            var tr = document.createElement('tr');
            var amountClass = t.amount >= 0 ? 'amount-positive' : 'amount-negative';
            var amountPrefix = t.amount >= 0 ? '+$' : '-$';
            var dateStr = t.created_at ? new Date(t.created_at).toLocaleString('es-ES') : '-';

            tr.innerHTML =
                '<td>' + (typeLabels[t.type] || t.type) + '</td>' +
                '<td class="' + amountClass + '">' + amountPrefix + formatNumber(Math.abs(t.amount)) + '</td>' +
                '<td>' + escapeHtml(t.description || '-') + '</td>' +
                '<td>' + dateStr + '</td>';
            tbody.appendChild(tr);
        });
    }

    function formatNumber(n) {
        return Number(n).toLocaleString('es-ES');
    }

    function escapeHtml(text) {
        if (!text) return '';
        var div = document.createElement('div');
        div.appendChild(document.createTextNode(text));
        return div.innerHTML;
    }
})();
