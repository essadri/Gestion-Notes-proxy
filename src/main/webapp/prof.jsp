<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.util.Map" %>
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

    private String formatInput(double val) {
        return String.format(Locale.US, "%.2f", val);
    }
%>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    @SuppressWarnings("unchecked")
    List<User> students = (List<User>) request.getAttribute("students");
    @SuppressWarnings("unchecked")
    List<Note> notes = (List<Note>) request.getAttribute("notes");
    @SuppressWarnings("unchecked")
    Map<Integer, Double> studentAverages = (Map<Integer, Double>) request.getAttribute("studentAverages");

    Integer filterStudentId = (Integer) request.getAttribute("filterStudentId");
    Double classAverageObj = (Double) request.getAttribute("classAverage");
    double classAverage = (classAverageObj != null) ? classAverageObj : 0.0;

    String successMessage = (String) request.getAttribute("successMessage");
    String errorMessage = (String) request.getAttribute("errorMessage");
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Portail des Notes — Espace Professeur</title>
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
            max-width: 1100px;
            margin: 28px auto;
            padding: 0 20px;
        }
        .alert {
            padding: 13px 16px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-size: 0.93rem;
            border-left: 5px solid;
        }
        .alert-success {
            background: #ecfdf5;
            border-color: #10b981;
            color: #065f46;
        }
        .alert-error {
            background: #fef2f2;
            border-color: #ef4444;
            color: #991b1b;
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
        .card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            overflow: hidden;
            margin-bottom: 24px;
        }
        .card-header {
            padding: 18px 22px;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }
        .card-header h2 {
            margin: 0;
            font-size: 1.1rem;
        }
        .filter-form {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }
        .filter-form select {
            padding: 8px 12px;
            border: 1px solid #cbd5e1;
            border-radius: 7px;
            font-size: 0.9rem;
            background: #ffffff;
        }
        .btn-filter {
            padding: 8px 14px;
            border: none;
            border-radius: 7px;
            background: #0f172a;
            color: #ffffff;
            font-size: 0.9rem;
            font-weight: 600;
            cursor: pointer;
        }
        .btn-filter:hover {
            background: #334155;
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th, td {
            padding: 12px 18px;
            text-align: left;
            border-bottom: 1px solid #f1f5f9;
            vertical-align: middle;
        }
        th {
            background: #f8fafc;
            font-size: 0.82rem;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            color: #64748b;
        }
        tbody tr:last-child td {
            border-bottom: none;
        }
        .inline-form {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .note-input {
            width: 90px;
            padding: 7px 10px;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            font-size: 0.92rem;
        }
        .btn-save {
            padding: 7px 13px;
            border: none;
            border-radius: 6px;
            background: #2563eb;
            color: #ffffff;
            font-size: 0.86rem;
            font-weight: 600;
            cursor: pointer;
        }
        .btn-save:hover {
            background: #1d4ed8;
        }
        .avg-chip {
            display: inline-block;
            padding: 3px 9px;
            border-radius: 999px;
            font-size: 0.82rem;
            font-weight: 600;
            background: #eff6ff;
            color: #1d4ed8;
        }
    </style>
</head>
<body>
<header class="topbar">
    <div class="topbar-left">
        <h1>Portail des Notes</h1>
        <span>Console de Gestion — Professeur</span>
    </div>
    <div class="topbar-right">
        <div class="user-pill"><%= esc(currentUser.getFullName()) %></div>
        <a class="logout-btn" href="<%= contextPath %>/logout">Déconnexion</a>
    </div>
</header>

<main class="container">
    <% if (successMessage != null) { %>
        <div class="alert alert-success"><%= esc(successMessage) %></div>
    <% } %>
    <% if (errorMessage != null) { %>
        <div class="alert alert-error"><%= esc(errorMessage) %></div>
    <% } %>

    <section class="kpi-grid">
        <div class="kpi-card">
            <div class="kpi-label">Étudiants</div>
            <div class="kpi-value"><%= students == null ? 0 : students.size() %></div>
        </div>
        <div class="kpi-card">
            <div class="kpi-label">Notes affichées</div>
            <div class="kpi-value"><%= notes == null ? 0 : notes.size() %></div>
        </div>
        <div class="kpi-card">
            <div class="kpi-label">Moyenne générale</div>
            <div class="kpi-value"><%= formatFr(classAverage) %> / 20</div>
        </div>
    </section>

    <section class="card">
        <div class="card-header">
            <h2>Gestion des notes</h2>
            <form class="filter-form" method="get" action="<%= contextPath %>/prof">
                <label for="studentFilter" style="font-size:0.88rem; color:#475569; font-weight:600;">Étudiant :</label>
                <select id="studentFilter" name="studentId">
                    <option value="">Tous les étudiants</option>
                    <% if (students != null) {
                        for (User st : students) {
                            boolean selected = filterStudentId != null && filterStudentId.intValue() == st.getId();
                    %>
                        <option value="<%= st.getId() %>" <%= selected ? "selected" : "" %>>
                            <%= esc(st.getFullName()) %> (<%= esc(st.getCne()) %>)
                        </option>
                    <%  }
                       } %>
                </select>
                <button type="submit" class="btn-filter">Filtrer</button>
            </form>
        </div>

        <table>
            <thead>
            <tr>
                <th>Étudiant</th>
                <th>CNE</th>
                <th>Moyenne</th>
                <th>Matière</th>
                <th>Note actuelle</th>
                <th>Modifier la note</th>
            </tr>
            </thead>
            <tbody>
            <% if (notes == null || notes.isEmpty()) { %>
                <tr>
                    <td colspan="6">Aucune note trouvée.</td>
                </tr>
            <% } else {
                for (Note note : notes) {
                    Double stAvg = (studentAverages != null) ? studentAverages.get(note.getStudentId()) : null;
            %>
                    <tr>
                        <td><strong><%= esc(note.getStudentName()) %></strong></td>
                        <td><%= esc(note.getStudentCne()) %></td>
                        <td>
                            <% if (stAvg != null) { %>
                                <span class="avg-chip"><%= formatFr(stAvg) %> / 20</span>
                            <% } %>
                        </td>
                        <td><%= esc(note.getMatiere()) %></td>
                        <td><strong><%= formatFr(note.getValeur()) %> / 20</strong></td>
                        <td>
                            <form class="inline-form" method="post" action="<%= contextPath %>/prof">
                                <input type="hidden" name="noteId" value="<%= note.getId() %>">
                                <% if (filterStudentId != null) { %>
                                    <input type="hidden" name="filterStudentId" value="<%= filterStudentId %>">
                                <% } %>
                                <input class="note-input" type="number" name="valeur"
                                       step="0.25" min="0" max="20"
                                       value="<%= formatInput(note.getValeur()) %>" required>
                                <button type="submit" class="btn-save">Enregistrer</button>
                            </form>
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
