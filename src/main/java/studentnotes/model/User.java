package studentnotes.model;

import java.io.Serializable;

/**
 * Représente un utilisateur authentifié (Étudiant ou Professeur).
 */
public class User implements Serializable {

    private static final long serialVersionUID = 1L;

    public enum Role {
        STUDENT,
        PROFESSOR
    }

    private final int id;
    private final String username;
    private final String fullName;
    private final Role role;
    private final String cne;

    public User(int id, String username, String fullName, Role role, String cne) {
        this.id = id;
        this.username = username;
        this.fullName = fullName;
        this.role = role;
        this.cne = cne;
    }

    public int getId() {
        return id;
    }

    public String getUsername() {
        return username;
    }

    public String getFullName() {
        return fullName;
    }

    public Role getRole() {
        return role;
    }

    public String getCne() {
        return cne;
    }

    public boolean isStudent() {
        return role == Role.STUDENT;
    }

    public boolean isProfessor() {
        return role == Role.PROFESSOR;
    }
}
