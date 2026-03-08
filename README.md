# dr-logistics — Distribution & Logistics Network / Red de Distribución y Logística

> A comprehensive logistics company management system for **DiversidadRP** (QBCore FiveM).

---

## 🇬🇧 English

### Features
- **Company Management**: Create and level up logistics companies (levels 1–10) with scaling bonuses
- **Fleet Management**: Purchase, sell, repair, and refuel delivery vehicles (Boxville, Benson, Mule, Pounder, Hauler)
- **Contract System**: Auto-generated delivery contracts with 15 different template types
- **Cargo Types**: General, Perishable (time-limited), Fragile (speed-limited), Hazardous (risk), Luxury (high-value)
- **Warehouse System**: 4 warehouse locations across Los Santos with varying capacities
- **Territory Control**: Contest and control 6 delivery zones for bonus rewards (+20%)
- **NUI Dashboard**: Real-time company stats, fleet status, contracts, and territory overview
- **Financial System**: Company vault with deposits, withdrawals, and full transaction history

### Dependencies
| Resource | Purpose |
|----------|---------|
| `qb-core` | Framework |
| `ox_lib` | UI menus, notifications, progress bars, callbacks |
| `oxmysql` | Database |
| `qb-target` | NPC/zone interactions |

### Installation
1. Copy `dr-logistics` into your resources folder
2. Import `install.sql` into your database
3. Add `ensure dr-logistics` to your `server.cfg` (after dependencies)
4. Restart server

### Database Tables
| Table | Purpose |
|-------|---------|
| `dr_logistics_companies` | Company data, level, reputation, vault |
| `dr_logistics_vehicles` | Fleet vehicles with condition/fuel tracking |
| `dr_logistics_contracts` | Delivery contracts with status tracking |
| `dr_logistics_warehouses` | Warehouse inventories |
| `dr_logistics_routes` | Saved delivery routes |
| `dr_logistics_territories` | Territory zones and ownership |
| `dr_logistics_transactions` | Financial transaction log |

---

## 🇪🇸 Español

### Características
- **Gestión de Empresas**: Crea y mejora empresas de logística (niveles 1–10) con bonificaciones escalables
- **Gestión de Flota**: Compra, vende, repara y reposta vehículos de reparto (Boxville, Benson, Mule, Pounder, Hauler)
- **Sistema de Contratos**: Contratos de entrega auto-generados con 15 tipos de plantilla diferentes
- **Tipos de Carga**: General, Perecederos (tiempo limitado), Frágil (velocidad limitada), Peligrosa (riesgo), Lujo (alto valor)
- **Sistema de Almacenes**: 4 ubicaciones de almacén en Los Santos con diferentes capacidades
- **Control de Territorios**: Disputa y controla 6 zonas de reparto para recompensas bonus (+20%)
- **Dashboard NUI**: Estadísticas en tiempo real, estado de la flota, contratos y resumen de territorios
- **Sistema Financiero**: Bóveda de empresa con depósitos, retiros e historial completo de transacciones

### Dependencias
| Recurso | Uso |
|---------|-----|
| `qb-core` | Framework |
| `ox_lib` | Menús UI, notificaciones, barras de progreso, callbacks |
| `oxmysql` | Base de datos |
| `qb-target` | Interacciones con NPC/zonas |

### Instalación
1. Copia `dr-logistics` en tu carpeta de recursos
2. Importa `install.sql` en tu base de datos
3. Añade `ensure dr-logistics` en tu `server.cfg` (después de las dependencias)
4. Reinicia el servidor

### Tablas de Base de Datos
| Tabla | Función |
|-------|---------|
| `dr_logistics_companies` | Datos de empresa, nivel, reputación, bóveda |
| `dr_logistics_vehicles` | Vehículos de flota con seguimiento de estado/combustible |
| `dr_logistics_contracts` | Contratos de entrega con seguimiento de estado |
| `dr_logistics_warehouses` | Inventarios de almacén |
| `dr_logistics_routes` | Rutas de entrega guardadas |
| `dr_logistics_territories` | Zonas de territorio y propiedad |
| `dr_logistics_transactions` | Registro de transacciones financieras |

---

### License
This resource is developed for DiversidadRP. All rights reserved.
