<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% request.setAttribute("pageTitle", "About Us – TSS Connect"); %>
<%@ include file="includes/header.jsp" %>

<main id="mainContent">
    <section class="bg-white border-bottom py-5">
        <div class="container" style="max-width: 1080px;">
            <span class="tss-hero-eyebrow"><i class="fa-solid fa-building-columns"></i>About TSS Connect</span>
            <h1 class="display-5 fw-bold mb-3">Empowering Students to Learn, Help, and Earn Together.</h1>
            <p class="lead text-muted mb-0" style="max-width: 720px;">
                TSS Connect (Task &amp; Student Services Platform) is a dedicated peer-to-peer marketplace built specifically for university communities — connecting students who have valuable skills with peers who need timely academic and creative assistance.
            </p>
        </div>
    </section>

    <section class="py-5">
        <div class="container" style="max-width: 1080px;">
            <div class="row g-4 mb-5">
                <div class="col-md-6">
                    <div class="tss-card p-4 h-100">
                        <div class="tss-cat-icon" style="background:var(--tss-primary-soft);color:var(--tss-primary);">
                            <i class="fa-solid fa-bullseye"></i>
                        </div>
                        <h2 class="h4 fw-bold mb-2">Our Mission</h2>
                        <p class="text-muted mb-0">
                            To make peer mentorship, technical collaboration, and academic services accessible, affordable, and transparent for every student — while helping skilled learners build portfolios and earn rewards responsibly.
                        </p>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="tss-card p-4 h-100">
                        <div class="tss-cat-icon" style="background:var(--tss-accent-soft);color:var(--tss-accent);">
                            <i class="fa-solid fa-eye"></i>
                        </div>
                        <h2 class="h4 fw-bold mb-2">Our Vision</h2>
                        <p class="text-muted mb-0">
                            To become the trusted digital skill ecosystem for campuses, bridging classroom learning with real-world freelancing workflows, clear accountability, and verified peer reputation.
                        </p>
                    </div>
                </div>
            </div>

            <h2 class="tss-section-title mb-4">Platform Objectives</h2>
            <div class="row g-4 mb-5">
                <div class="col-md-4">
                    <div class="tss-card p-4 h-100">
                        <h3 class="h6 fw-bold mb-2"><i class="fa-solid fa-handshake text-primary me-2"></i>Structured Collaboration</h3>
                        <p class="small text-muted mb-0">Every task moves cleanly through Open, Proposal Received, Assigned, In Progress, and Completed states with mutual confirmation.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="tss-card p-4 h-100">
                        <h3 class="h6 fw-bold mb-2"><i class="fa-solid fa-shield-halved text-success me-2"></i>Security &amp; Trust</h3>
                        <p class="small text-muted mb-0">PBKDF2 password hashing, prepared SQL statements, CSRF protection, ownership authorization checks, and admin moderation tools.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="tss-card p-4 h-100">
                        <h3 class="h6 fw-bold mb-2"><i class="fa-solid fa-wallet text-warning me-2"></i>Safe Demo Wallet</h3>
                        <p class="small text-muted mb-0">An internal MySQL-transactional wallet simulates balance checks, deductions, earnings, and duplicate-payment prevention clearly marked as academic demo transactions.</p>
                    </div>
                </div>
            </div>

            <div class="tss-card p-4 p-lg-5 bg-white">
                <div class="row align-items-center g-4">
                    <div class="col-lg-8">
                        <h2 class="h4 fw-bold mb-2">Technology Architecture</h2>
                        <p class="text-muted mb-3">Engineered using clean Model-View-Controller (MVC) separation with Data Access Objects (DAO), targeting Apache GlassFish 5 and NetBeans compatibility:</p>
                        <div class="d-flex flex-wrap gap-2">
                            <span class="tss-skill-chip">Java 8</span>
                            <span class="tss-skill-chip">JSP &amp; JSTL</span>
                            <span class="tss-skill-chip">Java Servlets 4.0</span>
                            <span class="tss-skill-chip">JDBC</span>
                            <span class="tss-skill-chip">MySQL 8.0</span>
                            <span class="tss-skill-chip">Apache GlassFish 5</span>
                            <span class="tss-skill-chip">Bootstrap 5</span>
                            <span class="tss-skill-chip">Font Awesome 6</span>
                        </div>
                    </div>
                    <div class="col-lg-4 text-lg-end">
                        <a href="<%= ctx %>/register.jsp" class="btn btn-tss-primary px-4">Join the Community</a>
                    </div>
                </div>
            </div>
        </div>
    </section>
</main>

<%@ include file="includes/footer.jsp" %>
