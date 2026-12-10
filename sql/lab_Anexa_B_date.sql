-- =====================================================================
--  Anexa B. Datele de lucru ale bazei BIBLIOTECA
--  Datele sunt fictive (inclusiv codurile ISBN, edițiile și persoanele);
--  titlurile și autorii operelor literare sunt reali.
--  Se rulează imediat după Anexa A, pe o schemă proaspăt creată.
--  Împrumuturile în curs sunt datate relativ la data curentă (SYSDATE).
-- =====================================================================

-- 1. Domenii (pk_domeniu_parinte = domeniul părinte)
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('LIT', 'Literatură', NULL);  -- 1
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('STI', 'Științe', NULL);  -- 2
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('TEH', 'Tehnică', NULL);  -- 3
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('ROM', 'Roman', 1);  -- 4
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('POE', 'Poezie', 1);  -- 5
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('SF', 'Științifico-fantastic', 1);  -- 6
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('POL', 'Polițist', 1);  -- 7
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('MAT', 'Matematică', 2);  -- 8
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('FIZ', 'Fizică', 2);  -- 9
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('INF', 'Informatică', 3);  -- 10
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('IE', 'Inginerie electrică', 3);  -- 11
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('BD', 'Baze de date', 10);  -- 12
INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('PRG', 'Programare', 10);  -- 13

-- 2. Edituri
INSERT INTO edituri (denumire, oras, tara) VALUES ('Polirom', 'Iași', 'România');  -- 1
INSERT INTO edituri (denumire, oras, tara) VALUES ('Humanitas', 'București', 'România');  -- 2
INSERT INTO edituri (denumire, oras, tara) VALUES ('Nemira', 'București', 'România');  -- 3
INSERT INTO edituri (denumire, oras, tara) VALUES ('Paladin', 'București', 'România');  -- 4
INSERT INTO edituri (denumire, oras, tara) VALUES ('Editura Tehnică', 'București', 'România');  -- 5
INSERT INTO edituri (denumire, oras, tara) VALUES ('Politehnium', 'Iași', 'România');  -- 6
INSERT INTO edituri (denumire, oras, tara) VALUES ('Prentice Hall', 'Upper Saddle River', 'SUA');  -- 7
INSERT INTO edituri (denumire, oras, tara) VALUES ('McGraw-Hill', 'New York', 'SUA');  -- 8
INSERT INTO edituri (denumire, oras, tara) VALUES ('Pearson', 'Londra', 'Marea Britanie');  -- 9
INSERT INTO edituri (denumire, oras, tara) VALUES ('MIT Press', 'Cambridge', 'SUA');  -- 10
INSERT INTO edituri (denumire, oras, tara) VALUES ('Editura Academiei', 'București', 'România');  -- 11

-- 3. Autori
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Rebreanu', 'Liviu', 1885, 1944, 'România');  -- 1
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Călinescu', 'George', 1899, 1965, 'România');  -- 2
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Preda', 'Marin', 1922, 1980, 'România');  -- 3
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Eliade', 'Mircea', 1907, 1986, 'România');  -- 4
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Sadoveanu', 'Mihail', 1880, 1961, 'România');  -- 5
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Dostoievski', 'Feodor', 1821, 1881, 'Rusia');  -- 6
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Orwell', 'George', 1903, 1950, 'Marea Britanie');  -- 7
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Saint-Exupéry', 'Antoine de', 1900, 1944, 'Franța');  -- 8
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Eminescu', 'Mihai', 1850, 1889, 'România');  -- 9
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Bacovia', 'George', 1881, 1957, 'România');  -- 10
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Asimov', 'Isaac', 1920, 1992, 'SUA');  -- 11
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Herbert', 'Frank', 1920, 1986, 'SUA');  -- 12
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Lem', 'Stanisław', 1921, 2006, 'Polonia');  -- 13
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Conan Doyle', 'Arthur', 1859, 1930, 'Marea Britanie');  -- 14
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Christie', 'Agatha', 1890, 1976, 'Marea Britanie');  -- 15
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Silberschatz', 'Abraham', NULL, NULL, 'SUA');  -- 16
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Korth', 'Henry F.', NULL, NULL, 'SUA');  -- 17
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Sudarshan', 'S.', NULL, NULL, 'India');  -- 18
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Elmasri', 'Ramez', NULL, NULL, 'SUA');  -- 19
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Navathe', 'Shamkant B.', NULL, NULL, 'SUA');  -- 20
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Kernighan', 'Brian', 1942, NULL, 'Canada');  -- 21
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Ritchie', 'Dennis', 1941, 2011, 'SUA');  -- 22
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Martin', 'Robert C.', 1952, NULL, 'SUA');  -- 23
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Cormen', 'Thomas H.', NULL, NULL, 'SUA');  -- 24
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Leiserson', 'Charles E.', NULL, NULL, 'SUA');  -- 25
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Rivest', 'Ronald L.', NULL, NULL, 'SUA');  -- 26
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Stein', 'Clifford', NULL, NULL, 'SUA');  -- 27
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Winand', 'Markus', NULL, NULL, 'Austria');  -- 28
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Popa', 'Dan', NULL, NULL, 'România');  -- 29
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Ionescu', 'Mihaela', NULL, NULL, 'România');  -- 30
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Vasilescu', 'Radu', NULL, NULL, 'România');  -- 31
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara) VALUES ('Creangă', 'Ion', 1837, 1889, 'România');  -- 32

-- 4. Cărți (pk_editura, pk_domeniu)
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 1
VALUES ('978-0-1037-7919-1', 'Ion', 1, 4, 1920, 512, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 2
VALUES ('978-0-1074-5838-2', 'Pădurea spânzuraților', 1, 4, 1922, 336, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 3
VALUES ('978-0-1111-3757-3', 'Enigma Otiliei', 2, 4, 1938, 480, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 4
VALUES ('978-0-1148-1676-4', 'Moromeții', 2, 4, 1955, 432, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 5
VALUES ('978-0-1185-9595-5', 'Maitreyi', 2, 4, 1933, 216, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 6
VALUES ('978-0-1222-7514-6', 'Baltagul', 1, 4, 1930, 176, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 7
VALUES ('978-0-1259-5433-7', 'Crimă și pedeapsă', 1, 4, 1866, 560, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 8
VALUES ('978-0-1296-3352-8', '1984', 1, 4, 1949, 352, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 9
VALUES ('978-0-1333-1271-9', 'Micul prinț', 2, 4, 1943, 112, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 10
VALUES ('978-0-1370-9190-0', 'Poezii', 2, 5, 1883, 304, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 11
VALUES ('978-0-1407-7109-1', 'Plumb', 2, 5, 1916, 96, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 12
VALUES ('978-0-1444-5028-2', 'Fundația', 4, 6, 1951, 288, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 13
VALUES ('978-0-1481-2947-3', 'Eu, robotul', 4, 6, 1950, 272, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 14
VALUES ('978-0-1518-0866-4', 'Dune', 3, 6, 1965, 704, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 15
VALUES ('978-0-1555-8785-5', 'Solaris', 3, 6, 1961, 240, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 16
VALUES ('978-0-1592-6704-6', 'Câinele din Baskerville', 1, 7, 1902, 224, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 17
VALUES ('978-0-1629-4623-7', 'Crima din Orient Express', 1, 7, 1934, 256, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 18
VALUES ('978-0-1666-2542-8', 'Database System Concepts', 8, 12, 2019, 1376, 'engleză');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 19
VALUES ('978-0-1703-0461-9', 'Fundamentals of Database Systems', 9, 12, 2016, 1272, 'engleză');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 20
VALUES ('978-0-1740-8380-0', 'SQL Performance Explained', NULL, 12, 2012, 204, 'engleză');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 21
VALUES ('978-0-1777-6299-1', 'The C Programming Language', 7, 13, 1978, 272, 'engleză');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 22
VALUES ('978-0-1814-4218-2', 'Clean Code', 7, 13, 2008, 464, 'engleză');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 23
VALUES ('978-0-1851-2137-3', 'Introduction to Algorithms', 10, 13, 2022, 1312, 'engleză');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 24
VALUES ('978-0-1888-0056-4', 'Analiză matematică pentru ingineri', 6, 8, 2018, 420, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 25
VALUES ('978-0-1925-7975-5', 'Fizică generală', 5, 9, 2015, 380, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 26
VALUES ('978-0-1962-5894-6', 'Măsurări electrice și electronice', 6, 11, 2020, 350, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 27
VALUES ('978-0-1999-3813-7', 'Mașini electrice', 5, 11, 2017, 410, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 28
VALUES ('978-0-2036-1732-8', 'Antologie de povestiri științifico-fantastice', 3, 6, 2021, 320, 'română');
INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba)  -- 29
VALUES ('978-0-2073-9651-9', 'Baze de date relaționale. Culegere de probleme', 6, 12, 2025, 260, 'română');

-- 5. Autorii cărților (pk_carte, pk_autor, ordine)
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES ( 1,  1, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES ( 2,  1, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES ( 3,  2, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES ( 4,  3, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES ( 5,  4, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES ( 6,  5, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES ( 7,  6, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES ( 8,  7, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES ( 9,  8, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (10,  9, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (11, 10, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (12, 11, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (13, 11, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (14, 12, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (15, 13, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (16, 14, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (17, 15, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (18, 16, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (18, 17, 2);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (18, 18, 3);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (19, 19, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (19, 20, 2);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (20, 28, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (21, 21, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (21, 22, 2);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (22, 23, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (23, 24, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (23, 25, 2);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (23, 26, 3);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (23, 27, 4);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (24, 29, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (24, 30, 2);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (25, 31, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (26, 31, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (26, 29, 2);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (27, 30, 1);
INSERT INTO carti_autori (pk_carte, pk_autor, ordine) VALUES (29, 29, 1);

-- 6. Exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft)
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0001',  1, DATE '2013-06-08', 79.70, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0002',  1, DATE '2014-11-15', 83.20, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0003',  1, DATE '2015-04-22', 86.70, 'CASAT', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0004',  1, DATE '2016-09-02', 90.20, 'UZAT', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0005',  2, DATE '2013-02-09', 76.10, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0006',  2, DATE '2014-07-16', 79.60, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0007',  3, DATE '2013-12-23', 73.00, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0008',  3, DATE '2014-05-03', 76.50, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0009',  3, DATE '2015-10-10', 80.00, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0010',  4, DATE '2013-03-17', 78.70, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0011',  4, DATE '2014-08-24', 82.20, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0012',  5, DATE '2013-01-04', 64.10, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0013',  5, DATE '2014-06-11', 67.60, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0014',  6, DATE '2013-11-18', 42.60, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0015',  6, DATE '2014-04-25', 46.10, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0016',  6, DATE '2015-09-05', 49.60, 'DETERIORAT', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0017',  7, DATE '2013-02-12', 91.50, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0018',  7, DATE '2014-07-19', 95.00, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0019',  8, DATE '2013-12-26', 77.70, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0020',  8, DATE '2014-05-06', 81.20, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0021',  8, DATE '2015-10-13', 60.20, 'PIERDUT', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0022',  9, DATE '2013-03-20', 39.70, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0023',  9, DATE '2014-08-27', 43.20, 'BUN', 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0024', 10, DATE '2013-01-07', 65.90, 'BUN', 'R2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0025', 10, DATE '2014-06-14', 69.40, 'BUN', 'R2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0026', 11, DATE '2013-11-21', 52.10, 'BUN', 'R2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0027', 12, DATE '2013-04-01', 74.80, 'BUN', 'R3');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0028', 12, DATE '2014-09-08', 53.80, 'BUN', 'R3');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0029', 13, DATE '2013-02-15', 55.70, 'BUN', 'R3');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0030', 14, DATE '2013-07-22', 102.40, 'BUN', 'R3');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0031', 14, DATE '2014-12-02', 105.90, 'NOU', 'R3');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0032', 15, DATE '2013-05-09', 63.00, 'BUN', 'R3');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0033', 16, DATE '2013-10-16', 64.90, 'BUN', 'R3');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0034', 17, DATE '2013-03-23', 71.60, 'BUN', 'R3');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0035', 17, DATE '2014-08-03', 50.60, 'BUN', 'R3');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0036', 18, DATE '2020-01-10', 200.00, 'BUN', 'T2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0037', 18, DATE '2021-06-17', 220.00, 'BUN', 'T2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0038', 19, DATE '2017-11-24', 240.00, 'BUN', 'T2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0039', 19, DATE '2018-04-04', 260.00, 'BUN', 'T2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0040', 20, DATE '2013-09-11', 180.00, 'BUN', 'T2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0041', 21, DATE '2013-02-18', 200.00, 'BUN', 'T2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0042', 21, DATE '2014-07-25', 220.00, 'BUN', 'T2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0043', 22, DATE '2013-12-05', 240.00, 'BUN', 'T2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0044', 22, DATE '2014-05-12', 260.00, 'NOU', 'T2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0045', 23, DATE '2023-10-19', 180.00, 'BUN', 'T2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0046', 23, DATE '2024-03-26', 200.00, 'BUN', 'T2');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0047', 24, DATE '2019-08-06', 84.50, 'BUN', 'S1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0048', 24, DATE '2020-01-13', 88.00, 'BUN', 'S1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0049', 24, DATE '2021-06-20', 67.00, 'BUN', 'S1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0050', 25, DATE '2016-11-27', 66.50, 'BUN', 'S1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0051', 25, DATE '2017-04-07', 70.00, 'BUN', 'S1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0052', 26, DATE '2021-09-14', 70.50, 'BUN', 'T1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0053', 26, DATE '2022-02-21', 74.00, 'BUN', 'T1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0054', 26, DATE '2023-07-01', 77.50, 'NOU', 'T1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0055', 27, DATE '2018-12-08', 87.00, 'BUN', 'T1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, stare, raft) VALUES ('BIB-0056', 28, DATE '2022-05-15', 57.00, 'BUN', 'R3');

-- 7. Categorii de cititori
INSERT INTO categorii_cititori (denumire, nr_max_imprumuturi, zile_imprumut, penalitate_zi) VALUES ('Student', 3, 14, 0.50);
INSERT INTO categorii_cititori (denumire, nr_max_imprumuturi, zile_imprumut, penalitate_zi) VALUES ('Cadru didactic', 5, 30, 0.50);
INSERT INTO categorii_cititori (denumire, nr_max_imprumuturi, zile_imprumut, penalitate_zi) VALUES ('Personal', 3, 21, 0.50);
INSERT INTO categorii_cititori (denumire, nr_max_imprumuturi, zile_imprumut, penalitate_zi) VALUES ('Extern', 2, 14, 1.00);

-- 8. Cititori
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 1
VALUES ('Popescu', 'Andrei', 'andrei.popescu@exemplu.ro', '0740111001', DATE '2004-03-15', DATE '2024-10-02', 1, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 2
VALUES ('Ionescu', 'Maria', 'maria.ionescu@exemplu.ro', '0740111002', DATE '2005-07-22', DATE '2024-10-03', 1, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 3
VALUES ('Rusu', 'Alexandru', 'alexandru.rusu@exemplu.ro', NULL, DATE '2003-11-09', DATE '2024-10-03', 1, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 4
VALUES ('Munteanu', 'Elena', 'elena.munteanu@exemplu.ro', '0740111004', DATE '2004-01-30', DATE '2024-10-07', 1, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 5
VALUES ('Ciobanu', 'Radu', 'radu.ciobanu@exemplu.ro', '0740111005', DATE '2005-05-05', DATE '2025-02-17', 1, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 6
VALUES ('Lungu', 'Ioana', 'ioana.lungu@exemplu.ro', '0740111006', DATE '2004-09-12', DATE '2025-02-20', 1, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 7
VALUES ('Stan', 'Mihai', 'mihai.stan@exemplu.ro', NULL, DATE '2003-06-18', DATE '2024-10-10', 1, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 8
VALUES ('Dumitrescu', 'Ana', 'ana.dumitrescu@exemplu.ro', '0745222001', DATE '1978-02-11', DATE '2018-09-15', 2, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 9
VALUES ('Moraru', 'Vasile', 'vasile.moraru@exemplu.ro', '0745222002', DATE '1965-12-01', DATE '2010-10-01', 2, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 10
VALUES ('Pavel', 'Cristina', 'cristina.pavel@exemplu.ro', '0745222003', DATE '1985-04-27', DATE '2020-03-02', 2, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 11
VALUES ('Gheorghiu', 'Dan', 'dan.gheorghiu@exemplu.ro', '0746333001', DATE '1990-08-08', DATE '2022-01-10', 3, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 12
VALUES ('Tudor', 'Simona', 'simona.tudor@exemplu.ro', NULL, DATE '1988-10-19', DATE '2023-05-15', 3, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 13
VALUES ('Marin', 'George', 'george.marin@exemplu.ro', '0747444001', DATE '1972-03-03', DATE '2025-01-20', 4, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 14
VALUES ('Constantinescu', 'Irina', 'irina.c@exemplu.ro', '0747444002', DATE '1999-12-24', DATE '2025-06-01', 4, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 15
VALUES ('Zaharia', 'Paul', 'paul.zaharia@exemplu.ro', '0740111015', DATE '2006-02-02', DATE '2025-10-06', 1, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 16
VALUES ('Nistor', 'Diana', 'diana.nistor@exemplu.ro', '0740111016', DATE '2002-07-07', DATE '2021-10-04', 1, 'N');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 17
VALUES ('Barbu', 'Ștefan', 'stefan.barbu@exemplu.ro', '0740111017', DATE '2005-01-14', DATE '2025-10-08', 1, 'D');
INSERT INTO cititori (nume, prenume, email, telefon, data_nasterii, data_inscriere, pk_categorie, activ)  -- 18
VALUES ('Ilie', 'Raluca', NULL, NULL, DATE '2006-09-29', DATE '2025-10-09', 1, 'D');

-- 9. Bibliotecari
INSERT INTO bibliotecari (nume, prenume, data_angajarii, pk_sef) VALUES ('Avram', 'Laura', DATE '2008-09-01', NULL);
INSERT INTO bibliotecari (nume, prenume, data_angajarii, pk_sef) VALUES ('Toma', 'Sorin', DATE '2014-03-01', 1);
INSERT INTO bibliotecari (nume, prenume, data_angajarii, pk_sef) VALUES ('Neagu', 'Carmen', DATE '2016-10-01', 1);
INSERT INTO bibliotecari (nume, prenume, data_angajarii, pk_sef) VALUES ('Dobre', 'Florin', DATE '2023-02-01', 2);

-- 10. Împrumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
-- 175 de împrumuturi încheiate (pk 1-175), între martie 2025 și noiembrie 2026
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 4, 5, 4, DATE '2025-03-14', DATE '2025-03-28', DATE '2025-03-24', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 9, 13, 3, DATE '2025-03-20', DATE '2025-04-03', DATE '2025-03-26', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (22, 16, 2, DATE '2025-03-22', DATE '2025-04-05', DATE '2025-04-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (42, 2, 3, DATE '2025-03-22', DATE '2025-04-05', DATE '2025-04-04', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (31, 4, 4, DATE '2025-03-24', DATE '2025-04-07', DATE '2025-04-07', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 1, 6, 1, DATE '2025-03-25', DATE '2025-04-08', DATE '2025-04-11', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 2, 11, 2, DATE '2025-03-30', DATE '2025-04-20', DATE '2025-04-14', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (50, 2, 3, DATE '2025-03-30', DATE '2025-04-13', DATE '2025-05-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (36, 10, 3, DATE '2025-04-09', DATE '2025-05-09', DATE '2025-04-25', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (44, 2, 2, DATE '2025-04-14', DATE '2025-04-28', DATE '2025-04-23', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 7, 1, 3, DATE '2025-04-22', DATE '2025-05-06', DATE '2025-04-28', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (21, 7, 4, DATE '2025-04-23', DATE '2025-05-07', DATE '2025-05-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (29, 16, 2, DATE '2025-04-24', DATE '2025-05-08', DATE '2025-05-22', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (27, 13, 2, DATE '2025-04-26', DATE '2025-05-10', DATE '2025-05-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (36, 2, 4, DATE '2025-05-12', DATE '2025-05-26', DATE '2025-05-25', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 4, 2, 2, DATE '2025-05-15', DATE '2025-05-29', DATE '2025-06-12', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 8, 16, 4, DATE '2025-05-15', DATE '2025-05-29', DATE '2025-05-30', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (37, 12, 2, DATE '2025-05-16', DATE '2025-06-06', DATE '2025-06-19', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (19, 5, 3, DATE '2025-05-27', DATE '2025-06-10', DATE '2025-06-08', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (15, 7, 3, DATE '2025-06-02', DATE '2025-06-16', DATE '2025-06-07', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (33, 12, 2, DATE '2025-06-06', DATE '2025-06-27', DATE '2025-07-04', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (24, 13, 2, DATE '2025-06-07', DATE '2025-06-21', DATE '2025-06-20', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (10, 4, 4, DATE '2025-06-15', DATE '2025-06-29', DATE '2025-06-28', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (38, 3, 4, DATE '2025-06-16', DATE '2025-06-30', DATE '2025-06-27', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (55, 4, 2, DATE '2025-06-17', DATE '2025-07-01', DATE '2025-07-01', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (14, 8, 3, DATE '2025-06-20', DATE '2025-07-20', DATE '2025-06-29', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 9, 1, 4, DATE '2025-06-25', DATE '2025-07-09', DATE '2025-07-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (41, 2, 3, DATE '2025-07-02', DATE '2025-07-16', DATE '2025-07-08', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (36, 10, 3, DATE '2025-07-04', DATE '2025-08-03', DATE '2025-07-08', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (30, 10, 4, DATE '2025-07-09', DATE '2025-08-08', DATE '2025-07-29', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (42, 11, 2, DATE '2025-07-17', DATE '2025-08-07', DATE '2025-08-25', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (11, 6, 4, DATE '2025-07-18', DATE '2025-08-01', DATE '2025-07-30', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (41, 10, 4, DATE '2025-07-19', DATE '2025-08-18', DATE '2025-08-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (31, 6, 3, DATE '2025-07-21', DATE '2025-08-04', DATE '2025-08-04', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 4, 6, 4, DATE '2025-07-26', DATE '2025-08-09', DATE '2025-08-03', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (23, 4, 4, DATE '2025-07-28', DATE '2025-08-11', DATE '2025-08-06', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (15, 6, 3, DATE '2025-08-04', DATE '2025-08-18', DATE '2025-08-16', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (36, 10, 3, DATE '2025-08-05', DATE '2025-09-04', DATE '2025-08-26', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 3, 6, 1, DATE '2025-08-09', DATE '2025-08-23', DATE '2025-08-20', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (41, 3, 2, DATE '2025-08-11', DATE '2025-08-25', DATE '2025-08-17', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (54, 13, 4, DATE '2025-08-11', DATE '2025-08-25', DATE '2025-08-27', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (12, 12, 3, DATE '2025-08-15', DATE '2025-09-05', DATE '2025-08-21', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (28, 3, 4, DATE '2025-08-19', DATE '2025-09-02', DATE '2025-08-26', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (43, 11, 2, DATE '2025-08-22', DATE '2025-09-12', DATE '2025-09-06', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 6, 7, 3, DATE '2025-08-22', DATE '2025-09-05', DATE '2025-08-31', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (19, 4, 3, DATE '2025-08-23', DATE '2025-09-06', DATE '2025-08-29', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (34, 11, 2, DATE '2025-08-27', DATE '2025-09-17', DATE '2025-09-17', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (17, 9, 1, DATE '2025-09-05', DATE '2025-10-05', DATE '2025-09-11', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 1, 8, 3, DATE '2025-09-07', DATE '2025-10-07', DATE '2025-10-09', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (43, 11, 2, DATE '2025-09-07', DATE '2025-09-28', DATE '2025-09-13', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 9, 13, 2, DATE '2025-09-13', DATE '2025-09-27', DATE '2025-10-13', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (23, 4, 3, DATE '2025-09-16', DATE '2025-09-30', DATE '2025-09-18', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (19, 8, 4, DATE '2025-09-22', DATE '2025-10-22', DATE '2025-10-03', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (42, 12, 2, DATE '2025-09-25', DATE '2025-10-16', DATE '2025-10-13', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (35, 6, 4, DATE '2025-09-26', DATE '2025-10-10', DATE '2025-09-30', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (41, 8, 2, DATE '2025-09-27', DATE '2025-10-27', DATE '2025-10-07', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (12, 2, 2, DATE '2025-10-05', DATE '2025-10-19', DATE '2025-10-16', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 8, 17, 4, DATE '2025-10-08', DATE '2025-10-22', DATE '2025-10-22', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 7, 6, 2, DATE '2025-10-13', DATE '2025-10-27', DATE '2025-10-27', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (32, 4, 2, DATE '2025-10-13', DATE '2025-10-27', DATE '2025-10-18', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (22, 5, 4, DATE '2025-10-14', DATE '2025-10-28', DATE '2025-10-21', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (30, 13, 2, DATE '2025-10-14', DATE '2025-10-28', DATE '2025-11-08', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (31, 4, 2, DATE '2025-10-17', DATE '2025-10-31', DATE '2025-10-26', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (44, 5, 3, DATE '2025-10-19', DATE '2025-11-02', DATE '2025-10-30', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (29, 8, 2, DATE '2025-10-22', DATE '2025-11-21', DATE '2025-11-30', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (50, 10, 3, DATE '2025-10-22', DATE '2025-11-21', DATE '2025-11-04', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (45, 7, 2, DATE '2025-10-27', DATE '2025-11-10', DATE '2025-11-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (13, 7, 4, DATE '2025-10-30', DATE '2025-11-13', DATE '2025-11-12', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (12, 6, 2, DATE '2025-11-01', DATE '2025-11-15', DATE '2025-11-07', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (15, 4, 1, DATE '2025-11-02', DATE '2025-11-16', DATE '2025-11-09', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (14, 12, 2, DATE '2025-11-02', DATE '2025-11-23', DATE '2025-11-23', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (44, 11, 2, DATE '2025-11-03', DATE '2025-11-24', DATE '2025-11-11', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (39, 8, 4, DATE '2025-11-04', DATE '2025-12-04', DATE '2025-11-18', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (16, 6, 2, DATE '2025-11-11', DATE '2025-11-25', DATE '2025-12-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (38, 6, 4, DATE '2025-11-11', DATE '2025-11-25', DATE '2025-11-21', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (19, 12, 4, DATE '2025-11-24', DATE '2025-12-15', DATE '2025-12-24', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (32, 2, 3, DATE '2025-11-26', DATE '2025-12-10', DATE '2025-12-01', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (31, 2, 4, DATE '2025-11-26', DATE '2025-12-10', DATE '2025-12-05', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (23, 6, 3, DATE '2025-11-30', DATE '2025-12-14', DATE '2025-12-07', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (14, 18, 3, DATE '2025-12-01', DATE '2025-12-15', DATE '2025-12-08', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (36, 8, 2, DATE '2025-12-21', DATE '2026-01-20', DATE '2026-01-05', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 1, 11, 2, DATE '2026-01-08', DATE '2026-01-29', DATE '2026-01-11', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (15, 6, 2, DATE '2026-01-08', DATE '2026-01-22', DATE '2026-01-16', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (40, 1, 2, DATE '2026-01-13', DATE '2026-01-27', DATE '2026-01-30', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (33, 1, 2, DATE '2026-01-13', DATE '2026-01-27', DATE '2026-01-20', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 4, 2, 3, DATE '2026-01-16', DATE '2026-01-30', DATE '2026-01-22', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 6, 6, 2, DATE '2026-01-16', DATE '2026-01-30', DATE '2026-02-01', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (26, 7, 4, DATE '2026-01-16', DATE '2026-01-30', DATE '2026-01-27', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (16, 9, 2, DATE '2026-01-31', DATE '2026-03-02', DATE '2026-02-10', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 7, 5, 4, DATE '2026-01-31', DATE '2026-02-14', DATE '2026-02-07', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (20, 1, 3, DATE '2026-01-31', DATE '2026-02-14', DATE '2026-02-05', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (11, 1, 3, DATE '2026-02-01', DATE '2026-02-15', DATE '2026-03-01', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 8, 6, 3, DATE '2026-02-02', DATE '2026-02-16', DATE '2026-03-01', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (40, 1, 4, DATE '2026-02-03', DATE '2026-02-17', DATE '2026-02-07', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (26, 6, 4, DATE '2026-02-04', DATE '2026-02-18', DATE '2026-02-13', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (24, 10, 2, DATE '2026-02-06', DATE '2026-03-08', DATE '2026-02-13', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 6, 5, 4, DATE '2026-02-09', DATE '2026-02-23', DATE '2026-02-23', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (10, 1, 3, DATE '2026-02-10', DATE '2026-02-24', DATE '2026-02-22', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (19, 5, 4, DATE '2026-02-13', DATE '2026-02-27', DATE '2026-02-17', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (47, 4, 2, DATE '2026-02-15', DATE '2026-03-01', DATE '2026-02-17', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (15, 18, 2, DATE '2026-02-15', DATE '2026-03-01', DATE '2026-02-23', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (20, 5, 2, DATE '2026-02-15', DATE '2026-03-01', DATE '2026-03-07', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (44, 1, 3, DATE '2026-02-18', DATE '2026-03-04', DATE '2026-03-05', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 9, 13, 3, DATE '2026-02-22', DATE '2026-03-08', DATE '2026-03-01', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (37, 6, 4, DATE '2026-02-26', DATE '2026-03-12', DATE '2026-03-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (41, 3, 3, DATE '2026-03-05', DATE '2026-03-19', DATE '2026-04-03', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 2, 5, 2, DATE '2026-03-06', DATE '2026-03-20', DATE '2026-03-16', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (15, 8, 3, DATE '2026-03-06', DATE '2026-04-05', DATE '2026-03-20', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 8, 10, 2, DATE '2026-03-08', DATE '2026-04-07', DATE '2026-03-31', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (36, 5, 4, DATE '2026-03-09', DATE '2026-03-23', DATE '2026-03-14', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 4, 11, 4, DATE '2026-03-11', DATE '2026-04-01', DATE '2026-03-20', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (20, 3, 3, DATE '2026-03-12', DATE '2026-03-26', DATE '2026-03-24', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 9, 12, 3, DATE '2026-03-17', DATE '2026-04-07', DATE '2026-03-31', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (16, 17, 2, DATE '2026-03-18', DATE '2026-04-01', DATE '2026-03-31', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 2, 9, 4, DATE '2026-03-19', DATE '2026-04-18', DATE '2026-03-24', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (14, 6, 3, DATE '2026-03-20', DATE '2026-04-03', DATE '2026-03-27', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 2, 1, 3, DATE '2026-03-25', DATE '2026-04-08', DATE '2026-04-07', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 7, 6, 2, DATE '2026-03-25', DATE '2026-04-08', DATE '2026-04-08', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (44, 5, 4, DATE '2026-03-29', DATE '2026-04-12', DATE '2026-04-05', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (19, 9, 4, DATE '2026-03-30', DATE '2026-04-29', DATE '2026-05-05', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (27, 14, 4, DATE '2026-04-10', DATE '2026-04-24', DATE '2026-04-21', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 5, 7, 4, DATE '2026-04-10', DATE '2026-04-24', DATE '2026-04-12', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (10, 18, 2, DATE '2026-04-12', DATE '2026-04-26', DATE '2026-04-24', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (53, 4, 3, DATE '2026-04-18', DATE '2026-05-02', DATE '2026-05-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (20, 9, 4, DATE '2026-04-18', DATE '2026-05-18', DATE '2026-05-29', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (16, 7, 4, DATE '2026-04-23', DATE '2026-05-07', DATE '2026-05-07', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 8, 9, 4, DATE '2026-04-30', DATE '2026-05-30', DATE '2026-06-05', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (48, 17, 4, DATE '2026-04-30', DATE '2026-05-14', DATE '2026-05-04', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (27, 4, 3, DATE '2026-05-05', DATE '2026-05-19', DATE '2026-05-15', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (43, 11, 2, DATE '2026-05-06', DATE '2026-05-27', DATE '2026-05-21', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (18, 9, 2, DATE '2026-05-09', DATE '2026-06-08', DATE '2026-05-29', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (36, 7, 4, DATE '2026-05-11', DATE '2026-05-25', DATE '2026-05-14', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (19, 14, 4, DATE '2026-05-16', DATE '2026-05-30', DATE '2026-06-14', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 1, 8, 3, DATE '2026-05-30', DATE '2026-06-29', DATE '2026-06-13', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (41, 5, 4, DATE '2026-06-04', DATE '2026-06-18', DATE '2026-06-06', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 2, 17, 4, DATE '2026-06-05', DATE '2026-06-19', DATE '2026-06-14', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 4, 9, 2, DATE '2026-06-05', DATE '2026-07-05', DATE '2026-07-17', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (43, 3, 4, DATE '2026-06-10', DATE '2026-06-24', DATE '2026-07-03', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (12, 11, 3, DATE '2026-06-11', DATE '2026-07-02', DATE '2026-07-22', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (31, 7, 4, DATE '2026-06-11', DATE '2026-06-25', DATE '2026-06-13', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (10, 4, 4, DATE '2026-06-18', DATE '2026-07-02', DATE '2026-07-06', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (35, 6, 2, DATE '2026-06-24', DATE '2026-07-08', DATE '2026-07-03', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (16, 1, 2, DATE '2026-06-27', DATE '2026-07-11', DATE '2026-07-01', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (14, 5, 4, DATE '2026-06-29', DATE '2026-07-13', DATE '2026-07-06', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (30, 6, 2, DATE '2026-07-05', DATE '2026-07-19', DATE '2026-07-14', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (15, 12, 2, DATE '2026-07-07', DATE '2026-07-28', DATE '2026-08-11', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (20, 11, 3, DATE '2026-07-13', DATE '2026-08-03', DATE '2026-07-16', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (42, 12, 2, DATE '2026-07-16', DATE '2026-08-06', DATE '2026-08-06', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (25, 2, 2, DATE '2026-07-18', DATE '2026-08-01', DATE '2026-07-24', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (56, 8, 4, DATE '2026-07-20', DATE '2026-08-19', DATE '2026-07-23', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (34, 12, 2, DATE '2026-07-23', DATE '2026-08-13', DATE '2026-08-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (18, 6, 3, DATE '2026-07-23', DATE '2026-08-06', DATE '2026-07-26', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (41, 10, 2, DATE '2026-07-31', DATE '2026-08-30', DATE '2026-08-03', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 8, 4, 2, DATE '2026-08-06', DATE '2026-08-20', DATE '2026-08-10', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (18, 6, 2, DATE '2026-08-06', DATE '2026-08-20', DATE '2026-08-30', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (36, 11, 4, DATE '2026-08-10', DATE '2026-08-31', DATE '2026-08-31', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (33, 6, 4, DATE '2026-08-12', DATE '2026-08-26', DATE '2026-08-16', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 1, 9, 4, DATE '2026-08-13', DATE '2026-09-12', DATE '2026-08-19', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (26, 4, 4, DATE '2026-08-17', DATE '2026-08-31', DATE '2026-08-19', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (31, 14, 3, DATE '2026-08-22', DATE '2026-09-05', DATE '2026-08-27', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (37, 12, 4, DATE '2026-08-29', DATE '2026-09-19', DATE '2026-09-06', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (31, 17, 4, DATE '2026-09-03', DATE '2026-09-17', DATE '2026-09-08', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 8, 8, 3, DATE '2026-09-14', DATE '2026-10-14', DATE '2026-10-04', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 6, 14, 2, DATE '2026-09-15', DATE '2026-09-29', DATE '2026-09-20', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (37, 9, 4, DATE '2026-09-18', DATE '2026-10-18', DATE '2026-10-26', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (31, 3, 4, DATE '2026-09-21', DATE '2026-10-05', DATE '2026-09-27', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (31, 1, 3, DATE '2026-09-29', DATE '2026-10-13', DATE '2026-10-04', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (48, 11, 4, DATE '2026-09-30', DATE '2026-10-21', DATE '2026-10-28', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 2, 12, 4, DATE '2026-10-01', DATE '2026-10-22', DATE '2026-10-11', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 4, 9, 3, DATE '2026-10-07', DATE '2026-11-06', DATE '2026-11-02', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (46, 8, 2, DATE '2026-10-10', DATE '2026-11-09', DATE '2026-10-19', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 2, 10, 4, DATE '2026-10-20', DATE '2026-11-19', DATE '2026-10-30', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 8, 8, 4, DATE '2026-10-30', DATE '2026-11-29', DATE '2026-11-15', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (43, 3, 2, DATE '2026-10-30', DATE '2026-11-13', DATE '2026-11-11', NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (18, 3, 3, DATE '2026-11-08', DATE '2026-11-22', DATE '2026-11-12', NULL);
-- 13 împrumuturi în curs (pk 176-188), datate relativ la ziua rulării scriptului:
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (41, 8, 4, TRUNC(SYSDATE) - 45, TRUNC(SYSDATE) - 15, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (30, 3, 4, TRUNC(SYSDATE) - 40, TRUNC(SYSDATE) - 26, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 1, 1, 3, TRUNC(SYSDATE) - 10, TRUNC(SYSDATE) + 4, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (14, 6, 2, TRUNC(SYSDATE) - 20, TRUNC(SYSDATE) - 6, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (19, 10, 4, TRUNC(SYSDATE) - 12, TRUNC(SYSDATE) + 18, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (26, 2, 3, TRUNC(SYSDATE) - 30, TRUNC(SYSDATE) - 16, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (33, 17, 4, TRUNC(SYSDATE) - 25, TRUNC(SYSDATE) - 11, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (55, 18, 2, TRUNC(SYSDATE) - 8, TRUNC(SYSDATE) + 6, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (36, 13, 3, TRUNC(SYSDATE) - 5, TRUNC(SYSDATE) + 9, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (45, 7, 4, TRUNC(SYSDATE) - 18, TRUNC(SYSDATE) - 4, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (47, 5, 2, TRUNC(SYSDATE) - 3, TRUNC(SYSDATE) + 11, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES (52, 14, 3, TRUNC(SYSDATE) - 6, TRUNC(SYSDATE) + 8, NULL, NULL);
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta, data_returnare, observatii)
VALUES ( 5, 4, 4, TRUNC(SYSDATE) - 2, TRUNC(SYSDATE) + 12, NULL, NULL);
-- 11. Rezervări (pk_carte, pk_cititor, data_rezervare, stare)
INSERT INTO rezervari (pk_carte, pk_cititor, data_rezervare, stare) VALUES ( 1,  5, DATE '2026-10-20', 'ACTIVA');
INSERT INTO rezervari (pk_carte, pk_cititor, data_rezervare, stare) VALUES (14,  6, DATE '2026-10-28', 'ACTIVA');
INSERT INTO rezervari (pk_carte, pk_cititor, data_rezervare, stare) VALUES (19, 10, DATE '2026-11-02', 'ACTIVA');
INSERT INTO rezervari (pk_carte, pk_cititor, data_rezervare, stare) VALUES ( 8,  3, DATE '2026-03-10', 'ONORATA');
INSERT INTO rezervari (pk_carte, pk_cititor, data_rezervare, stare) VALUES (12,  4, DATE '2026-05-02', 'ONORATA');
INSERT INTO rezervari (pk_carte, pk_cititor, data_rezervare, stare) VALUES ( 3, 13, DATE '2026-02-14', 'ANULATA');
INSERT INTO rezervari (pk_carte, pk_cititor, data_rezervare, stare) VALUES (18,  9, DATE '2026-09-15', 'ONORATA');
INSERT INTO rezervari (pk_carte, pk_cititor, data_rezervare, stare) VALUES (22,  1, DATE '2026-11-05', 'ACTIVA');
INSERT INTO rezervari (pk_carte, pk_cititor, data_rezervare, stare) VALUES (20,  8, DATE '2026-04-01', 'ANULATA');

-- 12. Penalități (pk_imprumut, suma, data_emitere, data_plata)
-- 34 de penalități, câte una pentru fiecare returnare întârziată; 8 neplătite (56 de lei)
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 6, 1.50, DATE '2025-04-11', DATE '2025-04-15');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 8, 9.50, DATE '2025-05-02', NULL);
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 13, 7.00, DATE '2025-05-22', DATE '2025-05-23');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 16, 7.00, DATE '2025-06-12', NULL);
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 17, 0.50, DATE '2025-05-30', DATE '2025-06-08');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 18, 6.50, DATE '2025-06-19', DATE '2025-07-05');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 21, 3.50, DATE '2025-07-04', DATE '2025-07-12');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 31, 9.00, DATE '2025-08-25', DATE '2025-09-04');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 41, 2.00, DATE '2025-08-27', DATE '2025-09-13');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 49, 1.00, DATE '2025-10-09', DATE '2025-10-25');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 51, 16.00, DATE '2025-10-13', DATE '2025-10-16');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 62, 11.00, DATE '2025-11-08', DATE '2025-11-21');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 65, 4.50, DATE '2025-11-30', DATE '2025-12-06');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 74, 3.50, DATE '2025-12-02', DATE '2025-12-11');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 76, 4.50, DATE '2025-12-24', DATE '2026-01-08');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 84, 1.50, DATE '2026-01-30', DATE '2026-02-01');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 87, 1.00, DATE '2026-02-01', DATE '2026-02-17');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 92, 7.00, DATE '2026-03-01', DATE '2026-03-22');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 93, 6.50, DATE '2026-03-01', NULL);
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 102, 3.00, DATE '2026-03-07', DATE '2026-03-17');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 103, 0.50, DATE '2026-03-05', DATE '2026-03-10');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 106, 7.50, DATE '2026-04-03', DATE '2026-04-19');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 120, 3.00, DATE '2026-05-05', DATE '2026-05-17');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 125, 5.50, DATE '2026-05-29', NULL);
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 127, 3.00, DATE '2026-06-05', DATE '2026-06-14');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 133, 15.00, DATE '2026-06-14', NULL);
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 137, 6.00, DATE '2026-07-17', NULL);
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 138, 4.50, DATE '2026-07-03', NULL);
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 139, 10.00, DATE '2026-07-22', DATE '2026-08-02');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 141, 2.00, DATE '2026-07-06', NULL);
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 146, 7.00, DATE '2026-08-11', DATE '2026-09-01');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 155, 5.00, DATE '2026-08-30', DATE '2026-09-12');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 165, 4.00, DATE '2026-10-26', DATE '2026-11-03');
INSERT INTO penalitati (pk_imprumut, suma, data_emitere, data_plata) VALUES ( 168, 3.50, DATE '2026-10-28', DATE '2026-11-05');

COMMIT;
