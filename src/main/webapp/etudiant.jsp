<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="studentnotes.model.Note" %>
<%@ page import="studentnotes.model.User" %>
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

    private String formatFr(double val) {
        return String.format(Locale.FRANCE, "%.2f", val);
    }

    private String appreciation(double val) {
        if (val >= 16.0) return "Très bien";
        if (val >= 14.0) return "Bien";
        if (val >= 12.0) return "Assez bien";
        if (val >= 10.0) return "Passable";
        return "Non validé";
    }
%>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Note> notes = (List<Note>) request.getAttribute("notes");
    Double moyenneObj = (Double) request.getAttribute("moyenne");
    double moyenne = (moyenneObj != null) ? moyenneObj : 0.0;
    String studentDisplayName = (String) request.getAttribute("studentDisplayName");
    if (studentDisplayName == null) studentDisplayName = currentUser.getFullName();
    String studentDisplayCne = (String) request.getAttribute("studentDisplayCne");
    if (studentDisplayCne == null) studentDisplayCne = currentUser.getCne();
    String errorMessage = (String) request.getAttribute("errorMessage");
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Portail des Notes — Espace Étudiant</title>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background: #f1f5f9;
            color: #0f172a;
        }
        .topbar {
            background: #0f172a;
            color: #ffffff;
            padding: 16px 28px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
        }
        .topbar-left h1 {
            margin: 0;
            font-size: 1.25rem;
        }
        .topbar-left span {
            font-size: 0.85rem;
            color: #94a3b8;
        }
        .topbar-right {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        .user-pill {
            background: #1e293b;
            padding: 7px 14px;
            border-radius: 999px;
            font-size: 0.88rem;
            color: #e2e8f0;
        }
        .logout-btn {
            text-decoration: none;
            background: #dc2626;
            color: #ffffff;
            padding: 8px 14px;
            border-radius: 7px;
            font-size: 0.88rem;
            font-weight: 600;
        }
        .logout-btn:hover {
            background: #b91c1c;
        }
        .container {
            max-width: 960px;
            margin: 28px auto;
            padding: 0 20px;
        }
        .alert-error {
            background: #fef2f2;
            border-left: 5px solid #ef4444;
            color: #991b1b;
            padding: 13px 16px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-size: 0.93rem;
        }
        .kpi-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 16px;
            margin-bottom: 24px;
        }
        .kpi-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 18px 20px;
        }
        .kpi-label {
            font-size: 0.84rem;
            color: #64748b;
            margin-bottom: 6px;
        }
        .kpi-value {
            font-size: 1.55rem;
            font-weight: 700;
            color: #0f172a;
        }
        .kpi-value.pass { color: #059669; }
        .kpi-value.fail { color: #dc2626; }
        .card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            overflow: hidden;
        }
        .card-header {
            padding: 18px 22px;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 8px;
        }
        .card-header h2 {
            margin: 0;
            font-size: 1.1rem;
        }
        .cne-tag {
            font-size: 0.85rem;
            color: #475569;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            padding: 4px 10px;
            border-radius: 6px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th, td {
            padding: 14px 22px;
            text-align: left;
            border-bottom: 1px solid #f1f5f9;
        }
        th {
            background: #f8fafc;
            font-size: 0.84rem;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            color: #64748b;
        }
        tbody tr:last-child td {
            border-bottom: none;
        }
        .note-val {
            font-weight: 700;
            font-size: 1rem;
        }
        .badge {
            display: inline-block;
            padding: 4px 10px;
            border-radius: 999px;
            font-size: 0.8rem;
            font-weight: 600;
        }
        .badge-ok {
            background: #ecfdf5;
            color: #065f46;
        }
        .badge-warn {
            background: #fef2f2;
            color: #991b1b;
        }
    </style>
</head>
<body>
<header class="topbar">
    <div class="topbar-left">
        <h1>Portail des Notes</h1>
        <span>Espace Étudiant</span>
    </div>
    <div class="topbar-right">
        <div class="user-pill"><%= esc(currentUser.getFullName()) %></div>
        <a class="logout-btn" href="<%= contextPath %>/logout">Déconnexion</a>
    </div>
</header>

<main class="container">
    <% if (errorMessage != null) { %>
        <div class="alert-error"><%= esc(errorMessage) %></div>
    <% } %>

    <section class="kpi-grid">
        <div class="kpi-card">
            <div class="kpi-label">Moyenne générale</div>
            <div class="kpi-value"><%= formatFr(moyenne) %> / 20</div>
        </div>
        <div class="kpi-card">
            <div class="kpi-label">Nombre de modules</div>
            <div class="kpi-value"><%= notes == null ? 0 : notes.size() %></div>
        </div>
        <div class="kpi-card">
            <div class="kpi-label">Résultat</div>
            <div class="kpi-value <%= moyenne >= 10.0 ? "pass" : "fail" %>">
                <%= moyenne >= 10.0 ? "Validé" : "Rattrapage" %>
            </div>
        </div>
    </section>

    <section class="card">
        <div class="card-header">
            <h2>Relevé de notes — <%= esc(studentDisplayName) %></h2>
            <% if (studentDisplayCne != null && !studentDisplayCne.isEmpty()) { %>
                <span class="cne-tag">CNE : <%= esc(studentDisplayCne) %></span>
            <% } %>
        </div>

        <table>
            <thead>
            <tr>
                <th>Matière</th>
                <th>Note / 20</th>
                <th>Appréciation</th>
            </tr>
            </thead>
            <tbody>
            <% if (notes == null || notes.isEmpty()) { %>
                <tr>
                    <td colspan="3">Aucune note enregistrée pour le moment.</td>
                </tr>
            <% } else {
                for (Note note : notes) { %>
                    <tr>
                        <td><%= esc(note.getMatiere()) %></td>
                        <td class="note-val"><%= formatFr(note.getValeur()) %> / 20</td>
                        <td>
                            <span class="badge <%= note.getValeur() >= 10.0 ? "badge-ok" : "badge-warn" %>">
                                <%= appreciation(note.getValeur()) %>
                            </span>
                        </td>
                    </tr>
            <%  }
               } %>
            </tbody>
        </table>
    </section>
</main>
</body>
</html>
