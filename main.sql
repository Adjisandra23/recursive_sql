CREATE TABLE pkm (
	id INT,
	nama VARCHAR(50),
	leader_id INT
)


INSERT INTO pkm VALUES
(1, 'Raditia Vindua, S.Si., M.Kom', NULL),
(2, 'Iis Istiqomah, S.Kom., M.Kom', 1),
(3, 'Adji Komara Sandra', 2),
(4, 'Arsad Frahmana', 3),
(5, 'Andini Rizki Puswari', 3),
(6, 'Fadil Zaelani', 3),
(7, 'Listiawati Ningsih', 3),
(8, 'Muhammad Nurachman Musyaffa', 3),
(9, 'Muhammad Khalifatul Ardi', 3),
(10, 'Nazwa Nurhaliza', 3),
(11, 'Philip Dimas Baskara Prayesti', 3),
(12, 'Rendy Aditya', 3)

SELECT *
FROM pkm

SELECT
	p.id,
	p.nama,
	k.nama AS nama_atasan
FROM pkm p
LEFT JOIN pkm k
	ON p.leader_id = k.id

WITH RECURSIVE pkm2 AS (
	SELECT
		id,
		nama,
		leader_id,
		CAST(NULL AS VARCHAR(50)) AS atasan
	FROM
		pkm
	WHERE
		leader_id IS NULL
	
	UNION ALl
	
	SELECT
		p1.id,
		p1.nama,
		p1.leader_id,
		p2.nama
	FROM pkm p1
	JOIN pkm2 p2
		ON p1.leader_id = p2.id
)	
SELECT *
FROM pkm2

INSERT INTO pkm VALUES
(13, 'Demas Sandi Fratama', 8)

WITH RECURSIVE pkm2 AS (
	SELECT
		id,
		nama,
		leader_id,
		CAST(nama AS TEXT) AS urutan_atasan
	FROM
		pkm
	WHERE
		leader_id IS NULL
	
	UNION ALl
	
	SELECT
		p1.id,
		p1.nama,
		p1.leader_id,
		CAST(CONCAT(p2.urutan_atasan, '  ->  ', p1.nama) AS TEXT)
	FROM pkm p1
	JOIN pkm2 p2
		ON p1.leader_id = p2.id
)	
SELECT *
FROM pkm2

SELECT
	p.id,
	p.nama,
	k.nama,
	m.nama
FROM pkm p
LEFT JOIN pkm k
	ON p.leader_id = k.id
LEFT JOIN pkm m
	ON k.leader_id = m.id




WITH RECURSIVE org_path AS (
    SELECT
        emp_id,
        emp_name,
        manager_id,
        CAST(emp_name AS VARCHAR(30)) AS path
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT
        e.emp_id,
        e.emp_name,
        e.manager_id,
        CAST(CONCAT(op.path, ' -> ', e.emp_name) AS VARCHAR(30))
    FROM employees e
    JOIN org_path op
        ON e.manager_id = op.emp_id
)
SELECT * FROM org_path;



WITH RECURSIVE status AS (
	SELECT
		emp_id,
		emp_name,
		manager_id,
		CAST(emp_name AS VARCHAR(30)) AS paths
	FROM employees
	WHERE manager_id IS NULL

	UNION ALL

	SELECT
		e.emp_id,
		e.emp_name,
		e.manager_id,
		CAST(CONCAT(s.paths, '  ->  ', e.emp_name) AS VARCHAR(30))
	FROM employees e
	JOIN status s
		ON e.manager_id = s.emp_id
)
SELECT *
FROM status

