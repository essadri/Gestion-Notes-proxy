SET NAMES utf8mb4;

DROP TABLE IF EXISTS notes;
DROP TABLE IF EXISTS utilisateurs;

CREATE TABLE utilisateurs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('STUDENT', 'PROFESSOR') NOT NULL,
    cne VARCHAR(30) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE notes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    matiere VARCHAR(100) NOT NULL,
    valeur DECIMAL(4,2) NOT NULL,
    UNIQUE KEY uq_student_matiere (student_id, matiere),
    CONSTRAINT fk_notes_student
        FOREIGN KEY (student_id) REFERENCES utilisateurs(id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 1 Professeur + 5 Etudiants
INSERT INTO utilisateurs (username, password, full_name, role, cne) VALUES
('prof', 'prof123', 'Pr. Karim Bennis', 'PROFESSOR', NULL),
('ahmed', 'ahmed123', 'Ahmed El Amrani', 'STUDENT', 'D130001'),
('sara', 'sara123', 'Sara Benali', 'STUDENT', 'D130002'),
('omar', 'omar123', 'Omar Haddad', 'STUDENT', 'D130003'),
('salma', 'salma123', 'Salma Idrissi', 'STUDENT', 'D130004'),
('youssef', 'youssef123', 'Youssef Tazi', 'STUDENT', 'D130005');

-- Notes des 5 etudiants (5 matieres chacun)
INSERT INTO notes (student_id, matiere, valeur)
SELECT u.id, n.matiere, n.valeur
FROM utilisateurs u
JOIN (
    SELECT 'ahmed' AS uname, 'Anglais' AS matiere, 10.00 AS valeur
    UNION ALL SELECT 'ahmed', 'Design Patterns', 12.00
    UNION ALL SELECT 'ahmed', 'Java EE', 14.50
    UNION ALL SELECT 'ahmed', 'Bases de Données', 13.50
    UNION ALL SELECT 'ahmed', 'Innovation', 15.00

    UNION ALL SELECT 'sara', 'Anglais', 16.00
    UNION ALL SELECT 'sara', 'Design Patterns', 17.50
    UNION ALL SELECT 'sara', 'Java EE', 18.00
    UNION ALL SELECT 'sara', 'Bases de Données', 16.50
    UNION ALL SELECT 'sara', 'Innovation', 17.00

    UNION ALL SELECT 'omar', 'Anglais', 11.50
    UNION ALL SELECT 'omar', 'Design Patterns', 13.00
    UNION ALL SELECT 'omar', 'Java EE', 12.50
    UNION ALL SELECT 'omar', 'Bases de Données', 14.00
    UNION ALL SELECT 'omar', 'Innovation', 13.50

    UNION ALL SELECT 'salma', 'Anglais', 15.00
    UNION ALL SELECT 'salma', 'Design Patterns', 14.50
    UNION ALL SELECT 'salma', 'Java EE', 16.00
    UNION ALL SELECT 'salma', 'Bases de Données', 15.50
    UNION ALL SELECT 'salma', 'Innovation', 14.00

    UNION ALL SELECT 'youssef', 'Anglais', 9.50
    UNION ALL SELECT 'youssef', 'Design Patterns', 11.00
    UNION ALL SELECT 'youssef', 'Java EE', 10.50
    UNION ALL SELECT 'youssef', 'Bases de Données', 12.00
    UNION ALL SELECT 'youssef', 'Innovation', 11.50
) n ON u.username = n.uname;
