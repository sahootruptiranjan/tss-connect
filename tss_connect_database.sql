-- ============================================================================
-- TSS CONNECT – TASK & STUDENT SERVICES PLATFORM
-- Complete MySQL 8.0 Database Schema & Demonstration Seed Data
-- ============================================================================
-- Demo Login Credentials (hashed with PBKDF2WithHmacSHA256, 100,000 iterations):
--   Admin:   admin@tssconnect.edu       / Admin@123
--   Student: aarav.sharma@campus.edu    / Student@123
--   Student: priya.nair@campus.edu      / Student@123
--   Student: rohan.verma@campus.edu     / Student@123
--   Student: ananya.iyer@campus.edu     / Student@123
--   Student: kabir.mehta@campus.edu     / Student@123
--   Student: sneha.patel@campus.edu     / Student@123
-- NOTE: Change these credentials immediately outside academic/demo use.
-- ============================================================================

DROP DATABASE IF EXISTS tss_connect_db;
CREATE DATABASE tss_connect_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE tss_connect_db;

-- ----------------------------------------------------------------------------
-- 1. ADMINS
-- ----------------------------------------------------------------------------
CREATE TABLE admins (
    admin_id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(150) NOT NULL,
    password_hash  VARCHAR(255) NOT NULL,
    role           VARCHAR(30)  NOT NULL DEFAULT 'SUPER_ADMIN',
    is_active      TINYINT(1)   NOT NULL DEFAULT 1,
    last_login     DATETIME     NULL,
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_admins_email (email)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. STUDENTS
-- ----------------------------------------------------------------------------
CREATE TABLE students (
    student_id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name           VARCHAR(100) NOT NULL,
    email               VARCHAR(150) NOT NULL,
    phone               VARCHAR(25)  NOT NULL,
    college_name        VARCHAR(160) NOT NULL,
    department          VARCHAR(100) NOT NULL,
    course              VARCHAR(100) NOT NULL,
    year_of_study       VARCHAR(30)  NULL,
    bio                 TEXT         NULL,
    skills              VARCHAR(500) NULL,
    profile_image       VARCHAR(255) NULL,
    password_hash       VARCHAR(255) NOT NULL,
    is_active           TINYINT(1)   NOT NULL DEFAULT 1,
    is_sample           TINYINT(1)   NOT NULL DEFAULT 0,
    avg_rating          DECIMAL(3,2) NOT NULL DEFAULT 0.00,
    total_reviews       INT UNSIGNED NOT NULL DEFAULT 0,
    remember_token_hash CHAR(64)     NULL,
    created_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_students_email (email),
    INDEX idx_students_department (department),
    INDEX idx_students_active (is_active),
    INDEX idx_students_rating (avg_rating DESC)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. CATEGORIES
-- ----------------------------------------------------------------------------
CREATE TABLE categories (
    category_id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(80)  NOT NULL,
    slug          VARCHAR(100) NOT NULL,
    description   VARCHAR(255) NULL,
    icon_class    VARCHAR(80)  NOT NULL DEFAULT 'fa-solid fa-briefcase',
    color_accent  VARCHAR(20)  NOT NULL DEFAULT '#4F46E5',
    is_active     TINYINT(1)   NOT NULL DEFAULT 1,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_categories_name (name),
    UNIQUE KEY uk_categories_slug (slug)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. TASKS (Covers both student task requests and offered student services)
-- ----------------------------------------------------------------------------
CREATE TABLE tasks (
    task_id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id          INT UNSIGNED NOT NULL,
    category_id         INT UNSIGNED NOT NULL,
    title               VARCHAR(160) NOT NULL,
    description         TEXT         NOT NULL,
    required_skills     VARCHAR(300) NULL,
    budget              DECIMAL(10,2) NOT NULL,
    deadline            DATE         NOT NULL,
    attachment_path     VARCHAR(255) NULL,
    attachment_name     VARCHAR(150) NULL,
    task_type           ENUM('REQUEST','SERVICE_OFFERING') NOT NULL DEFAULT 'REQUEST',
    status              ENUM('OPEN','PROPOSAL_RECEIVED','ASSIGNED','IN_PROGRESS','COMPLETED','CANCELLED') NOT NULL DEFAULT 'OPEN',
    provider_completed  TINYINT(1)   NOT NULL DEFAULT 0,
    client_confirmed    TINYINT(1)   NOT NULL DEFAULT 0,
    is_sample           TINYINT(1)   NOT NULL DEFAULT 0,
    created_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_tasks_student  FOREIGN KEY (student_id)  REFERENCES students(student_id)   ON DELETE CASCADE,
    CONSTRAINT fk_tasks_category FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT,
    INDEX idx_tasks_status (status),
    INDEX idx_tasks_type (task_type),
    INDEX idx_tasks_category (category_id),
    INDEX idx_tasks_student (student_id),
    INDEX idx_tasks_created (created_at DESC),
    INDEX idx_tasks_budget (budget)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. PROPOSALS
-- ----------------------------------------------------------------------------
CREATE TABLE proposals (
    proposal_id    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    task_id        INT UNSIGNED NOT NULL,
    student_id     INT UNSIGNED NOT NULL,
    bid_amount     DECIMAL(10,2) NOT NULL,
    delivery_days  INT UNSIGNED NOT NULL DEFAULT 3,
    cover_letter   TEXT         NOT NULL,
    status         ENUM('PENDING','ACCEPTED','REJECTED','WITHDRAWN') NOT NULL DEFAULT 'PENDING',
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_proposals_task    FOREIGN KEY (task_id)    REFERENCES tasks(task_id)       ON DELETE CASCADE,
    CONSTRAINT fk_proposals_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    UNIQUE KEY uk_proposal_task_student (task_id, student_id),
    INDEX idx_proposals_status (status),
    INDEX idx_proposals_student (student_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. TASK ASSIGNMENTS
-- ----------------------------------------------------------------------------
CREATE TABLE task_assignments (
    assignment_id  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    task_id        INT UNSIGNED NOT NULL,
    proposal_id    INT UNSIGNED NOT NULL,
    client_id      INT UNSIGNED NOT NULL,
    provider_id    INT UNSIGNED NOT NULL,
    agreed_amount  DECIMAL(10,2) NOT NULL,
    status         ENUM('ASSIGNED','IN_PROGRESS','SUBMITTED','COMPLETED','CANCELLED') NOT NULL DEFAULT 'ASSIGNED',
    started_at     DATETIME     NULL,
    submitted_at   DATETIME     NULL,
    completed_at   DATETIME     NULL,
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_assignment_task (task_id),
    UNIQUE KEY uk_assignment_proposal (proposal_id),
    CONSTRAINT fk_assign_task     FOREIGN KEY (task_id)     REFERENCES tasks(task_id)         ON DELETE CASCADE,
    CONSTRAINT fk_assign_proposal FOREIGN KEY (proposal_id) REFERENCES proposals(proposal_id) ON DELETE CASCADE,
    CONSTRAINT fk_assign_client   FOREIGN KEY (client_id)   REFERENCES students(student_id)   ON DELETE CASCADE,
    CONSTRAINT fk_assign_provider FOREIGN KEY (provider_id) REFERENCES students(student_id)   ON DELETE CASCADE,
    INDEX idx_assign_provider (provider_id),
    INDEX idx_assign_client (client_id),
    INDEX idx_assign_status (status)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 7. WALLETS
-- ----------------------------------------------------------------------------
CREATE TABLE wallets (
    wallet_id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id         INT UNSIGNED NOT NULL,
    available_balance  DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    total_earned       DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    total_spent        DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    total_topped_up    DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    created_at         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_wallets_student (student_id),
    CONSTRAINT fk_wallets_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 8. TRANSACTIONS (Simulated internal demo wallet ledger)
-- ----------------------------------------------------------------------------
CREATE TABLE transactions (
    transaction_id  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    txn_ref         VARCHAR(40)  NOT NULL,
    payment_key     VARCHAR(80)  NULL,
    task_id         INT UNSIGNED NULL,
    payer_id        INT UNSIGNED NULL,
    payee_id        INT UNSIGNED NULL,
    wallet_id       INT UNSIGNED NOT NULL,
    amount          DECIMAL(12,2) NOT NULL,
    txn_type        ENUM('CREDIT','DEBIT','TOPUP_DEMO','REFUND','BONUS_DEMO') NOT NULL,
    payment_status  ENUM('COMPLETED','PENDING','FAILED') NOT NULL DEFAULT 'COMPLETED',
    description     VARCHAR(255) NOT NULL,
    is_demo         TINYINT(1)   NOT NULL DEFAULT 1,
    is_sample       TINYINT(1)   NOT NULL DEFAULT 0,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_txn_ref (txn_ref),
    UNIQUE KEY uk_txn_payment_key (payment_key),
    CONSTRAINT fk_txn_task   FOREIGN KEY (task_id)   REFERENCES tasks(task_id)       ON DELETE SET NULL,
    CONSTRAINT fk_txn_payer  FOREIGN KEY (payer_id)  REFERENCES students(student_id) ON DELETE SET NULL,
    CONSTRAINT fk_txn_payee  FOREIGN KEY (payee_id)  REFERENCES students(student_id) ON DELETE SET NULL,
    CONSTRAINT fk_txn_wallet FOREIGN KEY (wallet_id) REFERENCES wallets(wallet_id)   ON DELETE CASCADE,
    INDEX idx_txn_wallet (wallet_id),
    INDEX idx_txn_created (created_at DESC),
    INDEX idx_txn_type (txn_type)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 9. MESSAGES
-- ----------------------------------------------------------------------------
CREATE TABLE messages (
    message_id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sender_id    INT UNSIGNED NOT NULL,
    receiver_id  INT UNSIGNED NOT NULL,
    task_id      INT UNSIGNED NULL,
    body         TEXT         NOT NULL,
    is_read      TINYINT(1)   NOT NULL DEFAULT 0,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_msg_sender   FOREIGN KEY (sender_id)   REFERENCES students(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_msg_receiver FOREIGN KEY (receiver_id) REFERENCES students(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_msg_task     FOREIGN KEY (task_id)     REFERENCES tasks(task_id)       ON DELETE SET NULL,
    INDEX idx_msg_pair (sender_id, receiver_id, created_at),
    INDEX idx_msg_receiver_unread (receiver_id, is_read)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 10. REVIEWS
-- ----------------------------------------------------------------------------
CREATE TABLE reviews (
    review_id    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    task_id      INT UNSIGNED NOT NULL,
    reviewer_id  INT UNSIGNED NOT NULL,
    reviewee_id  INT UNSIGNED NOT NULL,
    rating       TINYINT UNSIGNED NOT NULL,
    comment      TEXT         NOT NULL,
    is_sample    TINYINT(1)   NOT NULL DEFAULT 0,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_review_task_reviewer (task_id, reviewer_id),
    CONSTRAINT fk_review_task     FOREIGN KEY (task_id)     REFERENCES tasks(task_id)       ON DELETE CASCADE,
    CONSTRAINT fk_review_reviewer FOREIGN KEY (reviewer_id) REFERENCES students(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_review_reviewee FOREIGN KEY (reviewee_id) REFERENCES students(student_id) ON DELETE CASCADE,
    CONSTRAINT chk_review_rating  CHECK (rating BETWEEN 1 AND 5),
    INDEX idx_review_reviewee (reviewee_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 11. REPORTS
-- ----------------------------------------------------------------------------
CREATE TABLE reports (
    report_id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    reporter_id          INT UNSIGNED NOT NULL,
    reported_student_id  INT UNSIGNED NULL,
    task_id              INT UNSIGNED NULL,
    reason               VARCHAR(120) NOT NULL,
    description          TEXT         NOT NULL,
    status               ENUM('OPEN','INVESTIGATING','RESOLVED','DISMISSED') NOT NULL DEFAULT 'OPEN',
    admin_notes          TEXT         NULL,
    resolved_by          INT UNSIGNED NULL,
    created_at           TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at           TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_report_reporter FOREIGN KEY (reporter_id)         REFERENCES students(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_report_student  FOREIGN KEY (reported_student_id) REFERENCES students(student_id) ON DELETE SET NULL,
    CONSTRAINT fk_report_task     FOREIGN KEY (task_id)             REFERENCES tasks(task_id)       ON DELETE SET NULL,
    CONSTRAINT fk_report_admin    FOREIGN KEY (resolved_by)         REFERENCES admins(admin_id)     ON DELETE SET NULL,
    INDEX idx_reports_status (status)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 12. NOTIFICATIONS
-- ----------------------------------------------------------------------------
CREATE TABLE notifications (
    notification_id  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id       INT UNSIGNED NOT NULL,
    title            VARCHAR(120) NOT NULL,
    message          VARCHAR(255) NOT NULL,
    link_url         VARCHAR(255) NULL,
    is_read          TINYINT(1)   NOT NULL DEFAULT 0,
    created_at       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notif_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    INDEX idx_notif_student_read (student_id, is_read, created_at DESC)
) ENGINE=InnoDB;

-- ============================================================================
-- SEED DATA (Demonstration Records)
-- ============================================================================

-- Admin Account: admin@tssconnect.edu / Admin@123
INSERT INTO admins (full_name, email, password_hash, role, is_active) VALUES
('TSS Platform Administrator', 'admin@tssconnect.edu',
 'pbkdf2$100000$qAwO5vlo+Qr9WePnhM0fig==$LGRdW9BblUrf1I1B7JskeO9WHR4KdwDZkgxQ6Dos4do=',
 'SUPER_ADMIN', 1);

-- Categories (9 core student service categories)
INSERT INTO categories (name, slug, description, icon_class, color_accent, is_active) VALUES
('Programming & Coding',        'programming-coding',        'Java, Python, C++, DSA debugging, scripts, and code reviews.',         'fa-solid fa-code',             '#4F46E5', 1),
('Web Development',             'web-development',           'Responsive websites, JSP/Servlet apps, React UIs, and REST APIs.',     'fa-solid fa-globe',            '#2563EB', 1),
('Data Analytics',              'data-analytics',            'Excel dashboards, SQL queries, Python pandas, and Power BI visuals.',  'fa-solid fa-chart-line',       '#0891B2', 1),
('PPT & Presentation Design',   'ppt-presentation-design',   'Clean seminar decks, pitch slides, and infographic summaries.',        'fa-solid fa-display',          '#7C3AED', 1),
('Tutoring',                    'tutoring',                  'One-on-one concept tutoring, exam prep, and lab walkthroughs.',        'fa-solid fa-chalkboard-user',  '#059669', 1),
('Assignment Formatting',       'assignment-formatting',     'APA/IEEE citations, LaTeX/Word formatting, and polished reports.',     'fa-solid fa-file-lines',       '#D97706', 1),
('Proofreading',                'proofreading',              'Grammar polish, clarity edits, and academic tone refinement.',         'fa-solid fa-pen-nib',          '#DB2777', 1),
('Project Guidance',            'project-guidance',          'Capstone mentoring, ER diagrams, architecture reviews, and viva prep.','fa-solid fa-lightbulb',        '#4338CA', 1),
('Graphic Design',              'graphic-design',            'Campus posters, event banners, UI wireframes, and club logos.',        'fa-solid fa-palette',          '#E11D48', 1);

-- Sample Students (Password for all: Student@123)
INSERT INTO students (student_id, full_name, email, phone, college_name, department, course, year_of_study, bio, skills, password_hash, is_active, is_sample, avg_rating, total_reviews) VALUES
(1, 'Aarav Sharma',  'aarav.sharma@campus.edu',  '+91 98201 11223', 'National Institute of Technology', 'Computer Science',       'B.Tech CSE',      '4th Year',
 'Final-year CSE student specializing in Java, Spring/Servlet backends, MySQL schema design, and Python tutoring. Helped 40+ peers ship clean semester projects.',
 'Java, Python, MySQL, JSP, Data Structures, REST APIs',
 'pbkdf2$100000$3Pv0J4lVdHBhn8CoDTFrrA==$w9v03fq7/eZK7GgzecFPAzCiVslSQYKOc+BbQfZg6Iw=', 1, 1, 4.90, 2),

(2, 'Priya Nair',    'priya.nair@campus.edu',    '+91 98450 22334', 'St. Xavier Institute of Technology', 'Information Technology', 'B.Tech IT',       '3rd Year',
 'UI/UX designer and frontend developer passionate about responsive Bootstrap 5 interfaces, clean slide decks, and student startup landing pages.',
 'HTML5, CSS3, Bootstrap 5, Figma, UI Design, PowerPoint',
 'pbkdf2$100000$3syAaP6vCd725dYc7PHW3Q==$+9zIcGpcB8ou6d+36PiFnQHwSrBneSs+LPoPY/SfnvA=', 1, 1, 4.80, 1),

(3, 'Rohan Verma',   'rohan.verma@campus.edu',   '+91 97110 33445', 'Delhi Technological University',   'Data Science',           'M.Sc Data Science','2nd Year',
 'Data analytics mentor focused on Python pandas, SQL optimization, Power BI dashboards, and statistical report interpretation.',
 'Python, Pandas, SQL, Power BI, Excel, Statistics',
 'pbkdf2$100000$VlpDfQHqn33JEe/ouW/5FA==$1n/8b8b6uJo832GsbOUu/gXzId1Hsc86C/N3gTPBLZI=', 1, 1, 5.00, 1),

(4, 'Ananya Iyer',   'ananya.iyer@campus.edu',   '+91 98801 44556', 'PES University',                   'Computer Applications',  'MCA',             '2nd Year',
 'Academic editor and presentation specialist. I transform rough drafts into crisp IEEE-formatted documents and executive-ready seminar slides.',
 'PowerPoint, Canva, LaTeX, IEEE Formatting, Proofreading',
 'pbkdf2$100000$Y9s0Zf3qo6PO5X+VOXnS+A==$PF+NzKb/pE2ibwben8ubzR4GWc0swTLdwwBcQJx7WTk=', 1, 1, 4.70, 1),

(5, 'Kabir Mehta',   'kabir.mehta@campus.edu',   '+91 99202 55667', 'VIT Vellore',                      'Software Engineering',   'B.Tech SWE',      '3rd Year',
 'Full-stack learner who posts tasks for UI polish and loves mentoring juniors in C++, Git workflows, and lab debugging.',
 'C++, Java, Git, Linux, Technical Writing',
 'pbkdf2$100000$d02ljX5o0PD3b5SD9q3z9g==$DRf1ZIChLR9nLxRYqfzCgSO1IDwMkoBXxj9LoKt+vCA=', 1, 1, 4.50, 0),

(6, 'Sneha Patel',   'sneha.patel@campus.edu',   '+91 98981 66778', 'Nirma University',                 'Business & Analytics',   'MBA Tech',        '1st Year',
 'Design-minded management student offering poster graphics, pitch decks, and structured proofreading for case studies.',
 'Graphic Design, Canva, Pitch Decks, Proofreading, Excel',
 'pbkdf2$100000$mb42GzBFKepe2nrmYcJFSQ==$UUN2sOurlhI3qtvi/QvOkd9oWp6tPYxccKTkjjeLvWI=', 1, 1, 4.60, 0);

-- Wallets for sample students (₹demo balance)
INSERT INTO wallets (wallet_id, student_id, available_balance, total_earned, total_spent, total_topped_up) VALUES
(1, 1, 4200.00, 2300.00,  600.00, 2500.00),
(2, 2, 3100.00, 1800.00,  700.00, 2000.00),
(3, 3, 2800.00, 1600.00,  800.00, 2000.00),
(4, 4, 2400.00, 1100.00,  500.00, 1800.00),
(5, 5, 2100.00,    0.00, 1000.00, 3100.00),
(6, 6, 1750.00,  500.00,  750.00, 2000.00);

-- Offered Services (shown prominently on Explore Services & Home Page)
INSERT INTO tasks (task_id, student_id, category_id, title, description, required_skills, budget, deadline, task_type, status, is_sample) VALUES
(1, 1, 5, 'Python Programming Tutoring',
 'One-on-one 90-minute tutoring session covering Python basics, OOP, file handling, and mini-project debugging with practice exercises and annotated notes.',
 'Python, OOP, Problem Solving', 500.00, DATE_ADD(CURDATE(), INTERVAL 30 DAY), 'SERVICE_OFFERING', 'OPEN', 1),

(2, 4, 4, 'PowerPoint Presentation Design',
 'Modern, minimalist 12-to-15 slide academic or startup pitch deck designed with consistent typography, clean charts, speaker notes, and editable PPTX source.',
 'PowerPoint, Visual Storytelling, Charts', 300.00, DATE_ADD(CURDATE(), INTERVAL 30 DAY), 'SERVICE_OFFERING', 'OPEN', 1),

(3, 1, 8, 'Java Project Guidance',
 'Architecture walkthrough, JDBC/MySQL schema review, Servlet MVC refactoring, and GlassFish deployment mentoring for semester and capstone Java projects.',
 'Java, JSP, Servlets, JDBC, MySQL, GlassFish', 1000.00, DATE_ADD(CURDATE(), INTERVAL 45 DAY), 'SERVICE_OFFERING', 'OPEN', 1),

(4, 3, 3, 'Data Analytics Assistance',
 'End-to-end exploratory data analysis using Python pandas or Excel/Power BI. Includes data cleaning, KPI dashboard visuals, and clear summary insights.',
 'Python, Pandas, SQL, Power BI, Excel', 800.00, DATE_ADD(CURDATE(), INTERVAL 30 DAY), 'SERVICE_OFFERING', 'OPEN', 1),

(5, 2, 2, 'Website UI Design',
 'Responsive landing page or dashboard UI crafted with semantic HTML5, CSS3, and Bootstrap 5. Mobile-ready layout with clean Figma wireframe preview.',
 'HTML5, CSS3, Bootstrap 5, UI/UX, Figma', 1500.00, DATE_ADD(CURDATE(), INTERVAL 40 DAY), 'SERVICE_OFFERING', 'OPEN', 1),

(6, 4, 6, 'Assignment Formatting',
 'Professional Word or LaTeX formatting for lab manuals, project reports, and term papers including TOC, IEEE/APA references, figure numbering, and PDF export.',
 'MS Word, LaTeX, IEEE, APA', 200.00, DATE_ADD(CURDATE(), INTERVAL 21 DAY), 'SERVICE_OFFERING', 'OPEN', 1);

-- Student Task Requests (marketplace workflow demonstration)
INSERT INTO tasks (task_id, student_id, category_id, title, description, required_skills, budget, deadline, task_type, status, provider_completed, client_confirmed, is_sample) VALUES
(7, 5, 2, 'Build Responsive Club Event Landing Page',
 'Looking for a student developer to build a clean single-page site for our annual coding fest with schedule cards, speaker grid, FAQ accordion, and registration form.',
 'HTML5, CSS3, Bootstrap 5, JavaScript', 1200.00, DATE_ADD(CURDATE(), INTERVAL 10 DAY), 'REQUEST', 'PROPOSAL_RECEIVED', 0, 0, 1),

(8, 6, 3, 'Analyze Retail Sales CSV and Create KPI Deck',
 'Need help cleaning a 15,000-row sample retail CSV in Python or Excel and summarizing monthly revenue trends, top categories, and regional charts in a short report.',
 'Excel, Python, Data Visualization', 750.00, DATE_ADD(CURDATE(), INTERVAL 7 DAY), 'REQUEST', 'OPEN', 0, 0, 1),

(9, 2, 1, 'Debug Java Servlet Login & Session Issue',
 'My JDBC login servlet on GlassFish keeps redirecting back to login.jsp after authentication. Need a 45-minute code review and fix explanation.',
 'Java, Servlets, JSP, GlassFish', 600.00, DATE_ADD(CURDATE(), INTERVAL 5 DAY), 'REQUEST', 'OPEN', 0, 0, 1),

(10, 5, 4, 'Redesign Final-Year Capstone Viva Slides',
 'Have a rough 18-slide draft covering problem statement, ER diagram, and demo screenshots. Want crisp SaaS-style slides ready for faculty review.',
 'PowerPoint, Infographic Design', 450.00, DATE_ADD(CURDATE(), INTERVAL 6 DAY), 'REQUEST', 'IN_PROGRESS', 0, 0, 1),

(11, 5, 8, 'Database Normalization Review for Library App',
 'Completed a 3NF schema review, JDBC DAO sample code, and viva Q&A preparation for an academic library management project.',
 'MySQL, ER Diagram, JDBC', 1000.00, DATE_SUB(CURDATE(), INTERVAL 4 DAY), 'REQUEST', 'COMPLETED', 1, 1, 1),

(12, 6, 7, 'Proofread 2,500-Word Case Study Report',
 'Full grammar, flow, and executive-tone editing of an MBA marketing strategy case study with tracked changes and summary feedback.',
 'Proofreading, Academic Writing', 500.00, DATE_SUB(CURDATE(), INTERVAL 8 DAY), 'REQUEST', 'COMPLETED', 1, 1, 1),

(13, 3, 9, 'Create Tech Fest Poster & Instagram Kit',
 'Designed main A3 campus poster plus 3 square social media cards in matching dark navy and indigo theme for Hackathon 2026.',
 'Canva, Graphic Design, Typography', 800.00, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 'REQUEST', 'COMPLETED', 1, 1, 1);

-- Proposals
INSERT INTO proposals (proposal_id, task_id, student_id, bid_amount, delivery_days, cover_letter, status) VALUES
(1, 7, 2, 1150.00, 4, 'I have built three campus fest landing pages using Bootstrap 5 and clean CSS tokens. I can deliver mobile-first sections and send a Figma preview on day 1.', 'PENDING'),
(2, 7, 1, 1200.00, 5, 'I can craft the responsive front end and wire up form validation plus clean deployment instructions for your club hosting.', 'PENDING'),
(3, 10, 4, 450.00, 3, 'Happy to redesign your 18-slide viva deck into a cohesive navy-and-white visual story with clean diagrams and clear speaker prompts.', 'ACCEPTED'),
(4, 11, 1, 1000.00, 3, 'I specialize in MySQL 3NF schema design and JDBC DAOs. I will review your ER diagram, suggest indexes, and walk you through likely viva questions.', 'ACCEPTED'),
(5, 12, 4, 500.00, 2, 'I will edit grammar, conciseness, and transitions across the full 2,500-word draft while preserving your analytical voice.', 'ACCEPTED'),
(6, 13, 2, 800.00, 2, 'I can deliver the printable A3 poster and 3 crisp social cards with editable source links within 48 hours.', 'ACCEPTED');

-- Task Assignments
INSERT INTO task_assignments (assignment_id, task_id, proposal_id, client_id, provider_id, agreed_amount, status, started_at, submitted_at, completed_at) VALUES
(1, 10, 3, 5, 4,  450.00, 'IN_PROGRESS', DATE_SUB(NOW(), INTERVAL 1 DAY), NULL, NULL),
(2, 11, 4, 5, 1, 1000.00, 'COMPLETED',   DATE_SUB(NOW(), INTERVAL 7 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 4 DAY)),
(3, 12, 5, 6, 4,  500.00, 'COMPLETED',   DATE_SUB(NOW(), INTERVAL 10 DAY), DATE_SUB(NOW(), INTERVAL 9 DAY), DATE_SUB(NOW(), INTERVAL 8 DAY)),
(4, 13, 6, 3, 2,  800.00, 'COMPLETED',   DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY));

-- Sample Demo Transactions
INSERT INTO transactions (txn_ref, payment_key, task_id, payer_id, payee_id, wallet_id, amount, txn_type, payment_status, description, is_demo, is_sample, created_at) VALUES
('TSS-DEMO-1001', NULL, NULL, NULL, 1, 1, 2500.00, 'TOPUP_DEMO', 'COMPLETED', 'Demo wallet starter credit (Academic Simulation)', 1, 1, DATE_SUB(NOW(), INTERVAL 20 DAY)),
('TSS-DEMO-1002', NULL, NULL, NULL, 5, 5, 3100.00, 'TOPUP_DEMO', 'COMPLETED', 'Demo wallet starter credit (Academic Simulation)', 1, 1, DATE_SUB(NOW(), INTERVAL 18 DAY)),
('TSS-DEMO-1003', 'TASK_PAY_11_DEBIT',  11, 5, 1, 5, 1000.00, 'DEBIT',  'COMPLETED', 'Demo payment for task #11: Database Normalization Review', 1, 1, DATE_SUB(NOW(), INTERVAL 4 DAY)),
('TSS-DEMO-1004', 'TASK_PAY_11_CREDIT', 11, 5, 1, 1, 1000.00, 'CREDIT', 'COMPLETED', 'Demo earnings from task #11: Database Normalization Review', 1, 1, DATE_SUB(NOW(), INTERVAL 4 DAY)),
('TSS-DEMO-1005', 'TASK_PAY_12_DEBIT',  12, 6, 4, 6,  500.00, 'DEBIT',  'COMPLETED', 'Demo payment for task #12: Proofread Case Study Report', 1, 1, DATE_SUB(NOW(), INTERVAL 8 DAY)),
('TSS-DEMO-1006', 'TASK_PAY_12_CREDIT', 12, 6, 4, 4,  500.00, 'CREDIT', 'COMPLETED', 'Demo earnings from task #12: Proofread Case Study Report', 1, 1, DATE_SUB(NOW(), INTERVAL 8 DAY)),
('TSS-DEMO-1007', 'TASK_PAY_13_DEBIT',  13, 3, 2, 3,  800.00, 'DEBIT',  'COMPLETED', 'Demo payment for task #13: Tech Fest Poster & Instagram Kit', 1, 1, DATE_SUB(NOW(), INTERVAL 2 DAY)),
('TSS-DEMO-1008', 'TASK_PAY_13_CREDIT', 13, 3, 2, 2,  800.00, 'CREDIT', 'COMPLETED', 'Demo earnings from task #13: Tech Fest Poster & Instagram Kit', 1, 1, DATE_SUB(NOW(), INTERVAL 2 DAY));

-- Sample Messages
INSERT INTO messages (sender_id, receiver_id, task_id, body, is_read, created_at) VALUES
(5, 1, 11, 'Hi Aarav, thanks for agreeing to review my Library App schema. Uploading my draft tables shortly.', 1, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(1, 5, 11, 'Sounds great, Kabir! I will check foreign keys, indexes, and write down common normalization viva questions for you.', 1, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(5, 4, 10, 'Hi Ananya, I have shared the draft deck outline. Prefer dark navy headings with clean icons.', 1, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 5, 10, 'Got it! I am styling the ER diagram and KPI summary slides now. Will send a preview by tomorrow evening.', 0, DATE_SUB(NOW(), INTERVAL 6 HOUR)),
(2, 5, 7,  'Hello Kabir, I submitted a proposal for your Coding Fest landing page. Happy to share my previous club site link.', 0, DATE_SUB(NOW(), INTERVAL 3 HOUR));

-- Sample Reviews
INSERT INTO reviews (task_id, reviewer_id, reviewee_id, rating, comment, is_sample, created_at) VALUES
(11, 5, 1, 5, 'Aarav explained 3NF and indexing crystal clearly and helped fix two subtle foreign-key bugs before my lab demo. Highly recommended!', 1, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(11, 1, 5, 5, 'Great communication and well-prepared project requirements. Smooth collaboration from start to finish.', 1, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(12, 6, 4, 5, 'Very thorough proofreading! Every sentence read much sharper while keeping my exact arguments intact.', 1, DATE_SUB(NOW(), INTERVAL 8 DAY)),
(13, 3, 2, 5, 'Loved the cohesive poster and Instagram cards — delivered ahead of deadline and matched our fest branding perfectly.', 1, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(13, 2, 3, 5, 'Clear creative brief and prompt confirmation. Pleasure working with Rohan!', 1, DATE_SUB(NOW(), INTERVAL 2 DAY));

-- Sample Report (for Admin Dashboard demo)
INSERT INTO reports (reporter_id, reported_student_id, task_id, reason, description, status, created_at) VALUES
(6, NULL, 9, 'Clarification Needed', 'Sample flagged item to demonstrate admin issue moderation workflow. Verify external links before posting.', 'OPEN', DATE_SUB(NOW(), INTERVAL 1 DAY));

-- Sample Notifications
INSERT INTO notifications (student_id, title, message, link_url, is_read, created_at) VALUES
(5, 'New Proposal Received', 'Priya Nair submitted a ₹1,150 proposal on "Build Responsive Club Event Landing Page".', 'task-details.jsp?id=7', 0, DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(5, 'New Proposal Received', 'Aarav Sharma submitted a ₹1,200 proposal on "Build Responsive Club Event Landing Page".', 'task-details.jsp?id=7', 0, DATE_SUB(NOW(), INTERVAL 2 HOUR)),
(5, 'Task Completed', 'Payment of ₹1,000.00 (Demo) processed for "Database Normalization Review for Library App".', 'my-tasks.jsp', 1, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(1, 'Demo Earnings Credited', '₹1,000.00 (Demo) credited to your TSS Connect wallet for task #11.', 'my-tasks.jsp#wallet', 0, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(4, 'Task In Progress', 'You are assigned to "Redesign Final-Year Capstone Viva Slides". Mark complete once delivered.', 'task-details.jsp?id=10', 0, DATE_SUB(NOW(), INTERVAL 1 DAY));

-- Recompute student ratings strictly from seeded reviews for data consistency
UPDATE students s
LEFT JOIN (
    SELECT reviewee_id, ROUND(AVG(rating), 2) AS avg_r, COUNT(*) AS cnt_r
    FROM reviews
    GROUP BY reviewee_id
) r ON r.reviewee_id = s.student_id
SET s.avg_rating = COALESCE(r.avg_r, 0.00),
    s.total_reviews = COALESCE(r.cnt_r, 0);

