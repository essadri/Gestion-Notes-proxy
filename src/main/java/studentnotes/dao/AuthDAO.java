package studentnotes.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import studentnotes.model.User;

/**
 * DAO d'authentification des utilisateurs dans la base MySQL.
 */
public class AuthDAO {

    private static final String AUTH_SQL =
            "SELECT id, username, full_name, role, cne "
                    + "FROM utilisateurs "
                    + "WHERE username = ? AND password = ? AND role = ?";

    /**
     * Vérifie les identifiants et le rôle de l'utilisateur.
     *
     * @return l'utilisateur authentifié, ou null si les informations sont invalides
     */
    public User authenticate(String username, String password, User.Role role) throws SQLException {
        if (username == null || password == null || role == null) {
            return null;
        }
        String cleanUsername = username.trim();
        if (cleanUsername.isEmpty() || password.isEmpty()) {
            return null;
        }

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(AUTH_SQL)) {
            ps.setString(1, cleanUsername);
            ps.setString(2, password);
            ps.setString(3, role.name());

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new User(
                            rs.getInt("id"),
                            rs.getString("username"),
                            rs.getString("full_name"),
                            User.Role.valueOf(rs.getString("role")),
                            rs.getString("cne"));
                }
            }
        }
        return null;
    }
}
