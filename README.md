# TSS Connect – Task & Student Services Platform

A full-stack, student-to-student task marketplace and academic services web application built with **Java 8, JSP, JSTL, Java Servlets 4.0, JDBC, MySQL 8.0, Bootstrap 5, and Font Awesome 6**, designed for **Apache GlassFish 5** and **Apache NetBeans**.

## Project Structure (MVC Architecture)

```text
tss_connect_database.sql       # Complete 12-table MySQL 8.0 schema + seed data
pom.xml                        # NetBeans-compatible Maven WAR configuration
src/main/resources/
  db.properties                # Local MySQL connection settings
src/main/java/
  controller/                  # Java Servlets (Login, Register, Logout, Task, Proposal, Wallet, Profile, Message, Review, Admin, Upload)
  dao/                         # JDBC DAO classes using PreparedStatements & transactions
  filter/                      # Global SecurityFilter (UTF-8, CSRF, headers, auth guards, remember-me)
  model/                       # Domain entity POJOs
  util/                        # DBConnection, PasswordUtil (PBKDF2), ValidationUtil, FileUploadUtil
src/main/webapp/
  index.jsp, about.jsp, services.jsp, login.jsp, register.jsp, error.jsp
  dashboard.jsp, post-task.jsp, browse-tasks.jsp, task-details.jsp
  my-tasks.jsp, profile.jsp, messages.jsp, reviews.jsp
  admin-login.jsp, admin-dashboard.jsp
  includes/                    # header.jsp, footer.jsp, sidebar.jsp, alerts.jsp
  assets/css/, assets/js/      # SaaS design system & accessible JS helpers
  WEB-INF/                     # web.xml & glassfish-web.xml (/tss-connect)
```

## Quick Setup Guide (Windows + MySQL 8.0 + GlassFish 5 + NetBeans)

### 1. Import the MySQL Database
Run `tss_connect_database.sql` in **MySQL Workbench** or via CLI:
```powershell
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p < tss_connect_database.sql
```
This creates `tss_connect_db` with all 12 normalized tables, foreign keys, indexes, 9 categories, 6 sample student accounts, 6 featured student services, sample task requests, proposals, demo transactions, messages, reviews, notifications, and 1 sample report.

### 2. Configure MySQL Credentials
Edit `src/main/resources/db.properties` and replace `CHANGE_ME` with your local MySQL root password (or set the `TSS_DB_PASSWORD` environment variable):
```properties
db.username=root
db.password=YOUR_LOCAL_MYSQL_PASSWORD
```

### 3. Open & Run in NetBeans (or Deploy via CLI)
**In Apache NetBeans:**
1. Choose **File → Open Project** and select this folder (`TSS- Project java`).
2. Confirm **Server** is set to **GlassFish Server 5.0** and **Java Platform** is **JDK 8**.
3. Right-click the project → **Run**.
4. Open `http://localhost:8080/tss-connect/`.

**Via Maven + GlassFish CLI:**
```powershell
& "C:\Program Files\Apache NetBeans\java\maven\bin\mvn.cmd" clean package
& "C:\Users\tranj\GlassFish_Server\glassfish\bin\asadmin.bat" start-domain domain1
& "C:\Users\tranj\GlassFish_Server\glassfish\bin\asadmin.bat" deploy --force target\tss-connect.war
```

## Demo Login Credentials
All demo accounts use PBKDF2WithHmacSHA256 password hashing (100,000 iterations):

| Role | Email | Password |
| :--- | :--- | :--- |
| Administrator | `admin@tssconnect.edu` | `Admin@123` |
| Student | `aarav.sharma@campus.edu` | `Student@123` |
| Student | `priya.nair@campus.edu` | `Student@123` |
| Student | `rohan.verma@campus.edu` | `Student@123` |
| Student | `ananya.iyer@campus.edu` | `Student@123` |
| Student | `kabir.mehta@campus.edu` | `Student@123` |
| Student | `sneha.patel@campus.edu` | `Student@123` |

## Important Notes
- **Demo Wallet Disclaimer:** All wallet balances, starter bonuses, top-ups, and task payments are **simulated academic demo transactions** using atomic MySQL transactions (`SELECT ... FOR UPDATE` + unique `payment_key` constraints to prevent duplicate payments). No real money is processed.
- **Persistent Uploads:** Uploaded profile pictures and task attachments are saved to `%USERPROFILE%\tss_connect_uploads\` (override via `TSS_UPLOAD_DIR`) and served securely through `/uploads/*` so uploads persist across redeployments and cannot execute as JSPs.
- **Password Reset Notice:** The Forgot Password interface records reset requests and informs the user that no outbound SMTP server is configured in this local academic setup.
