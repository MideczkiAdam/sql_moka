--1
CREATE DATABASE szalloda DEFAULT CHARACTER SET utf8 COLLATE utf8_hungarian_ci;

USE szalloda;
--2
DELIMITER //
CREATE FUNCTION atlagEletkor(megadottDatum DATETIME)
RETURNS DOUBLE
BEGIN
    DECLARE eredmeny DOUBLE;
    SET eredmeny = (SELECT AVG(eletkor) FROM foglalasok INNER JOIN vendegek ON foglalasok.vendegId = vendegek.id WHERE datum = megadottDatum);
    IF (eredmeny IS NULL) THEN
        RETURN -1;
    ELSE 
        RETURN eredmeny;
    END IF;
END; //
DELIMITER;

SELECT atlagEletkor("2020-08-29")

--3
DELIMITER //
CREATE PROCEDURE maxEletkorAtlag()
BEGIN
    SELECT DATE(datum), COUNT(*) FROM foglalasok
    GROUP BY DATE(datum)
    ORDER BY atlagEletkor(DATE(datum)) DESC
    LIMIT 1;
END; //
DELIMITER;

CALL maxEletkorAtlag();

--4
DELIMITER //
CREATE PROCEDURE szobakArban(alsohatar INT, felsohatar INT)
BEGIN
    DECLARE db INT;
    SET db = (SELECT COUNT(*) FROM szobak WHERE ar BETWEEN alsohatar and felsohatar);
    IF db = 0 THEN
        SELECT "nincs a feltételnek megfelelo szoba!" as message;
    ELSE 
        SELECT szobaszam, ferohelyek FROM szobak WHERE ar BETWEEN alsohatar and felsohatar;
    END IF;
END; //
DELIMITER;

CALL szobakArban(10, 2000000);

--5
DELIMITER //
DROP PROCEDURE IF EXISTS szobakAtlagEletkor;
CREATE PROCEDURE szobakAtlagEletkor(keresettEletkor INT)
BEGIN
    CREATE TEMPORARY TABLE eredmeny AS
    SELECT szobaszam, AVG(vendegek.eletkor) as "átlagos életkor"
    FROM szobak INNER JOIN foglalasok ON szobak.id = foglalasok.szobaId INNER JOIN vendegek ON foglalasok.vendegId = vendegek.id
    GROUP BY szobaszam 
    HAVING ABS(AVG(vendegek.eletkor) - keresettEletkor) <= 2;
    IF ((SELECT COUNT(*) FROM eredmeny)!=0) THEN
        SELECT * FROM eredmeny;
    ELSE
        SELECT "Nincs a feltételnek megfelelő szoba";
    END IF;
END; //
DELIMITER;

DROP TABLE eredmeny;
CALL szobakAtlagEletkor(40);

--6
DELIMITER //
CREATE FUNCTION foglalasokFelettiAr(honap INT) RETURNS INT
BEGIN
    DECLARE db INT;
    SELECT COUNT(*) INTO db FROM foglalasok INNER JOIN szobak ON foglalasok.szobaId = szobak.id WHERE MONTH(foglalasok.datum) = honap AND szobak.ar > (SELECT AVG(ar) FROM szobak);
    RETURN db;
END; //
DELIMITER;
 
SELECT foglalasokFelettiAr(3);

--7
DELIMITER //
CREATE PROCEDURE utolsoFoglalasok()
BEGIN
    SELECT foglalasok.datum, vendegek.nev, szobak.szobaszam FROM foglalasok INNER JOIN vendegek ON foglalasok.vendegId = vendegek.id INNER JOIN szobak ON foglalasok.szobaId = szobak.id
    WHERE foglalasok.datum = (SELECT MAX(datum) FROM foglalasok);
END; //
DELIMITER;

CALL utolsoFoglalasok();