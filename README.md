<div align="center">

# 🌍 Global Trade SCM 🚢

### ✨ Smart Supply Chains Without Borders ✨

![Java](https://img.shields.io/badge/Java-17-ED8B00?logo=openjdk&logoColor=white&style=for-the-badge)
![Jakarta EE](https://img.shields.io/badge/Jakarta_EE-Enterprise-007396?style=for-the-badge)
![Payara](https://img.shields.io/badge/Payara-6-0A9EDC?style=for-the-badge)
![MySQL](https://img.shields.io/badge/MySQL-Database-4479A1?logo=mysql&logoColor=white&style=for-the-badge)
![Maven](https://img.shields.io/badge/Maven-Multi--Module-C71A36?logo=apachemaven&logoColor=white&style=for-the-badge)

🚚 Logistics &nbsp;•&nbsp; 🛃 Customs &nbsp;•&nbsp; 🏭 Warehouse &nbsp;•&nbsp; 🤝 Vendors

</div>

---

Global Trade SCM is a multi-tier supply chain management system for international trade. It brings shipment logistics, customs clearance, warehouse inventory and vendor collaboration into one platform, with a dedicated portal for each role.

---

## 📚 Table of Contents

- [🚀 Features](#-features)
- [📸 Screenshots](#-screenshots)
- [🧰 Technology Stack](#-technology-stack)
- [🧩 Architecture](#-architecture)
- [🏁 Getting Started](#-getting-started)
- [🧪 Testing](#-testing)
- [🔮 Future Improvements](#-future-improvements)
- [🎓 Author](#-author)

---

## 🚀 Features

### 👥 Role-Based Portals

| Portal | Role | Main functions |
|---|---|---|
| 🚚 Logistics | `LOGISTIC_COORDINATOR` | Create shipments, update routes and statuses, track deliveries |
| 🛃 Customs | `CUSTOM_AGENT` | Review trade documents, update clearance status, calculate tariffs and VAT from HS codes |
| 🏭 Warehouse | `WAREHOUSE_MANAGER` | Record inbound stock, dispatch orders, monitor low stock |
| 🤝 Vendor | `VENDOR` | Acknowledge orders, upload documents, review performance |

### ⏰ Automated Background Jobs

| Job | Schedule | Action |
|---|---|---|
| 📦 Shipment delay detection | Every 15 minutes | Marks overdue shipments as `DELAYED` |
| 📄 Document expiry scan | Daily at midnight | Expires documents and places their shipments on customs hold |
| 📉 Stock replenishment scan | Daily at 2:00 AM | Raises reorder alerts for low stock |
| ⭐ Vendor performance evaluation | Monthly, on the 1st | Scores vendors on delivery and compliance |

### 🔐 Security and Reliability

- Role-based access control with `@RolesAllowed`
- Ownership checks so that vendors can access only their own records
- Session invalidation at login to prevent session fixation
- Container-managed transactions with rollback on business errors
- Audit logging interceptor that records the caller, method and execution time
- Consistent JSON error responses through JAX-RS exception mappers

---

## 📸 Screenshots

### 📊 Dashboard
<div align="center">

![Dashboard](assets/gt-dashboard.png)

</div>

### 🚚 Logistics Portal
<div align="center">

![Logistics Portal](assets/gt-logistic.png)

</div>

### 📄 Shipment Documents
<div align="center">

![Shipment Documents](assets/gt-shipment-document.png)

</div>

### 🛃 Customs Agent Portal
<div align="center">

![Customs Agent Portal](assets/gt-custom-agent.png)

</div>

### 🏭 Warehouse Inventory
<div align="center">

![Warehouse Inventory](assets/gt-warehouse-inventory.png)

</div>

### 🤝 Vendor Portal
<div align="center">

![Vendor Portal](assets/gt-vendor.png)

</div>

### 📍 Vendor Tracking
<div align="center">

![Vendor Tracking](assets/gt-vendor-tracking.png)

</div>

### 🚫 Access Forbidden (403)
<div align="center">

![Access Forbidden](assets/gt-forbidden.png)

</div>

---

## 🧰 Technology Stack

| Layer | Technology |
|---|---|
| ☕ Language | Java 17 |
| 🎨 Presentation | JSP, Servlets, web filters, Tailwind CSS |
| 🔌 API | JAX-RS (REST) |
| 🧠 Business | EJB (Stateless and Singleton), Timer Service, Interceptors |
| 🗂 Persistence | JPA |
| 🔐 Security | Jakarta Security, JDBC Realm |
| 💾 Database | MySQL |
| 🖥 Application server | Payara 6 |
| 📦 Build | Maven (multi-module, EAR packaging) |
| 🧪 Testing | Apache JMeter, Apache Benchmark, Postman, browser developer tools |

---

## 🧩 Architecture

```
globaltrade-scm/
├── assets/      # Screenshots
├── scm-core/    # Shared entities and data transfer objects
├── scm-ejb/     # Session beans, timers, interceptors, transactions
├── scm-web/     # REST endpoints, servlets, filters, JSP pages
├── scm-ear/     # Enterprise archive packaging
└── pom.xml      # Parent POM
```

---

## 🏁 Getting Started

### ✅ Prerequisites

- JDK 17
- Payara Server 6
- MySQL Server
- MySQL Connector/J
- IntelliJ IDEA (recommended)

### 📥 1. Clone the Repository

```bash
git clone <your-repository-url>
cd globaltrade-scm
```

### 💾 2. Prepare the Database

Create the `globaltrade_scm_db` database. Once the `users`, `roles` and `user_roles` tables exist and contain data, create the view used for authentication:

```sql
USE globaltrade_scm_db;

CREATE OR REPLACE VIEW v_user_roles AS
SELECT
    u.username AS user_id,
    u.password AS password_hash,
    r.role_name AS role_name,
    u.status AS account_status
FROM users u
JOIN user_roles ur ON u.id = ur.user_id
JOIN roles r ON ur.role_id = r.id
WHERE u.status = 'ACTIVE';
```

### 🔧 3. Configure Payara

Copy the MySQL Connector/J JAR into the `lib` folder of your Payara domain, start the server and open the Admin Console at `http://localhost:4848`.

**JDBC Connection Pool** (Resources → JDBC → JDBC Connection Pools)

| Setting | Value |
|---|---|
| Pool name | `global-trade-pool` |
| Resource type | `javax.sql.DataSource` |
| Datasource class | `com.mysql.cj.jdbc.MysqlDataSource` |
| Pool size | Minimum 16, maximum 64, resize 4 |

Additional properties:

| Property | Value |
|---|---|
| `serverName` | `localhost` |
| `portNumber` | `3306` |
| `databaseName` | `globaltrade_scm_db` |
| `user` | `<your-db-user>` |
| `password` | `<your-db-password>` |
| `useSSL` | `false` (local development only) |
| `allowPublicKeyRetrieval` | `true` (local development only) |
| `serverTimezone` | `UTC` |

**JDBC Resource** (Resources → JDBC → JDBC Resources)

| Setting | Value |
|---|---|
| JNDI name | `jdbc/GlobalTradeDS` |
| Pool name | `global-trade-pool` |

**Security Realm** (Configurations → server-config → Security → Realms)

Create a realm named `GlobalTradeRealm` with the class `com.sun.enterprise.security.auth.realm.jdbc.JDBCRealm`.

| Property | Value |
|---|---|
| `jaas-context` | `jdbcRealm` |
| `datasource-jndi` | `jdbc/GlobalTradeDS` |
| `user-table` | `v_user_roles` |
| `user-name-column` | `user_id` |
| `password-column` | `password_hash` |
| `group-table` | `v_user_roles` |
| `group-name-column` | `role_name` |
| `digest-algorithm` | `SHA-256` |
| `encoding` | `Hex` |

### 🚀 4. Deploy with IntelliJ IDEA

1. Go to **Run → Edit Configurations** and add a local **Payara Server** (or GlassFish Server) configuration.
2. Set the Payara home directory, select Java 17 and keep the admin port as `4848`.
3. In the **Deployment** tab, add the `scm-ear:ear` artifact.
4. Set the application context to `/scm`.
5. Click **Run** or **Debug**.

### 🌐 5. Access the Application

Open `http://localhost:8080/scm/login/login.jsp` and sign in with a user that has one of the four roles.

---

## 🧪 Testing

- ✅ 21 functional test cases passed, covering login, access control, shipments, documents, inventory, timers, auditing and error handling
- ✅ 5 scalability scenarios passed, including 100 simultaneous tracking lookups and 100 simultaneous stock and shipment updates
- 💻 Tests were run on a local server

---

## 🔮 Future Improvements

- Server-side pagination for large data sets
- Optimistic locking on inventory records
- Tuning the HTTP thread pool against the JDBC connection pool
- Asynchronous audit logging
- Timer coordination for clustered deployments

---

## 🎓 Author

**Shenura Rasheen**

Developed for the Business Component Development II module.

---

<div align="center">

⭐ **If you like this project, give it a star!** ⭐

Made with ☕ and 💙

</div>