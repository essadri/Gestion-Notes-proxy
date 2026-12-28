package studentnotes.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Fournit une connexion JDBC vers la base de données MySQL ecole_db.
 */
public class DatabaseConnection {

    private static final String URL =
            "jdbc:mysql://localhost:3306/ecole_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8";
    private static final String USER = "tp_user";
    private static final String PASSWORD = "tp_pass123";

    private DatabaseConnection() {
    }

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException ex) {
            throw new SQLException("Pilote JDBC MySQL introuvable.", ex);
        }
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
