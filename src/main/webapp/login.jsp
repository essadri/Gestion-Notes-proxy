<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%!
    private String esc(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>
<%
    String enteredUsername = (String) request.getAttribute("enteredUsername");
    if (enteredUsername == null) {
        enteredUsername = "";
    }
    String selectedRole = (String) request.getAttribute("selectedRole");
    if (selectedRole == null || selectedRole.isEmpty()) {
        selectedRole = "STUDENT";
    }
    String errorMessage = (String) request.getAttribute("errorMessage");
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Portail des Notes — Connexion</title>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            min-height: 100vh;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background: linear-gradient(135deg, #0f172a 0%, #1e3a5f 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
            color: #0f172a;
        }
        .login-card {
            width: 100%;
            max-width: 420px;
            background: #ffffff;
            border-radius: 14px;
            box-shadow: 0 20px 45px rgba(15, 23, 42, 0.35);
            padding: 34px 30px;
        }
        .brand {
            text-align: center;
            margin-bottom: 26px;
        }
        .brand-badge {
            display: inline-block;
            background: #eff6ff;
            color: #1d4ed8;
            font-size: 0.78rem;
            font-weight: 700;
            letter-spacing: 0.05em;
            text-transform: uppercase;
            padding: 5px 12px;
            border-radius: 999px;
            margin-bottom: 10px;
        }
        .brand h1 {
            margin: 0 0 6px 0;
            font-size: 1.55rem;
            color: #0f172a;
        }
        .brand p {
            margin: 0;
            color: #64748b;
            font-size: 0.92rem;
        }
        .alert-error {
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #991b1b;
            padding: 12px 14px;
            border-radius: 8px;
            font-size: 0.9rem;
            margin-bottom: 18px;
        }
        label {
            display: block;
            font-size: 0.88rem;
            font-weight: 600;
            color: #334155;
            margin-bottom: 6px;
            margin-top: 14px;
        }
        input[type="text"],
        input[type="password"],
        select {
            width: 100%;
            padding: 11px 13px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 0.95rem;
            background: #f8fafc;
            color: #0f172a;
            transition: border-color 0.15s, background 0.15s;
        }
        input[type="text"]:focus,
        input[type="password"]:focus,
        select:focus {
            outline: none;
            border-color: #2563eb;
            background: #ffffff;
        }
        .role-group {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
            margin-top: 6px;
        }
        .role-option {
            position: relative;
        }
        .role-option input {
            position: absolute;
            opacity: 0;
            pointer-events: none;
        }
        .role-option span {
            display: block;
            text-align: center;
            padding: 10px 12px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 0.92rem;
            font-weight: 600;
            color: #475569;
            background: #f8fafc;
            cursor: pointer;
            transition: all 0.15s;
        }
        .role-option input:checked + span {
            background: #eff6ff;
            border-color: #2563eb;
            color: #1d4ed8;
        }
        button {
            width: 100%;
            margin-top: 24px;
            padding: 12px 16px;
            border: none;
            border-radius: 8px;
            background: #1d4ed8;
            color: #ffffff;
            font-size: 0.98rem;
            font-weight: 600;
            cursor: pointer;
            transition: background 0.15s;
        }
        button:hover {
            background: #1e40af;
        }
        .footer-note {
            margin-top: 20px;
            text-align: center;
            font-size: 0.8rem;
            color: #94a3b8;
        }
    </style>
</head>
<body>
<div class="login-card">
    <div class="brand">
        <span class="brand-badge">Espace Académique</span>
        <h1>Portail des Notes</h1>
        <p>Connectez-vous pour accéder à votre espace</p>
    </div>

    <% if (errorMessage != null) { %>
        <div class="alert-error"><%= esc(errorMessage) %></div>
    <% } %>

    <form method="post" action="<%= contextPath %>/login">
        <label for="username">Nom d'utilisateur</label>
        <input id="username" type="text" name="username" value="<%= esc(enteredUsername) %>"
               placeholder="Ex : ahmed ou prof" required autofocus>

        <label for="password">Mot de passe</label>
        <input id="password" type="password" name="password" placeholder="Votre mot de passe" required>

        <label>Profil</label>
        <div class="role-group">
            <label class="role-option">
                <input type="radio" name="role" value="STUDENT"
                       <%= "STUDENT".equals(selectedRole) ? "checked" : "" %>>
                <span>Étudiant</span>
            </label>
            <label class="role-option">
                <input type="radio" name="role" value="PROFESSOR"
                       <%= "PROFESSOR".equals(selectedRole) ? "checked" : "" %>>
                <span>Professeur</span>
            </label>
        </div>

        <button type="submit">Se connecter</button>
    </form>

    <div class="footer-note">Année universitaire 2026–2027</div>
</div>
</body>
</html>
