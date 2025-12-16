--1.	Hozz létre a lokális SQL szerveren szalloda néven adatbázist! Az adatbázis alapértelmezett rendezési sorrendje a magyar szabályok szerinti legyen! Állítsd be az UTF8 kódolást alapértelmezettnek az adatbázis létrehozásánál!

CREATE DATABASE szalloda DEFAULT CHARACTER SET utf8 COLLATE utf8_hungarian_ci;

--2.	Készíts tárolt függvényt, amelynek paraméterében megadható a foglalás dátuma, és visszaadja azon a napon a vendégek átlagos életkorát! Ha nincs ilyen dátumú foglalás, akkor adjon vissza -1-et!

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


--3.Készíts tárolt eljárást (paraméter nélkül), amely kiírja annak azt a dátumot, és a foglalások számát, amikor a vendégek átlag életkora a legnagyobb! Használd fel az előbb megírt függvényt. Ha nem tudtad megoldani, akkor egy fix értékkel dolgozz!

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


--4.	Készíts tárolt eljárást, amelynek paramétereiben meg lehet adni egy alsó és egy felső határt, majd kiírja azoknak a szobáknak a szobaszámát, férőhelyeinek számát, amelyeknek az árai a határok között vannak! (A határokat beleértve) Ha nincs ilyen szoba, akkor jelenjen meg, hogy „nincs a feltételnek megfelelő szoba!”.

DELIMITER //
CREATE PROCEDURE szobakArban(alsohatar INT, felsohatar INT)
BEGIN
    DECLARE db INT;
    SELECT COUNT(*) INTO db FROM szobak WHERE ar BETWEEN alsohatar and felsohatar;
    IF db = 0 THEN
        SELECT "nincs a feltételnek megfelelo szoba!" as message;
    ELSE 
        SELECT szobaszam, ferohelyek FROM szobak WHERE ar BETWEEN alsohatar and felsohatar;
    END IF;
END; //
DELIMITER;

CALL szobakArban(100, 200)

--5.	Készíts tárolt eljárást, amelynek paraméterében meg lehet adni egy életkort, majd kiírja azoknak a szobáknak a számát és a vendégek átlagos életkorát, amelyekben az átlagos életkor a paraméterben megadott értéktől legfeljebb 2-vel tér el! A számolt mező címkéje legyen „átlagos életkor”. Ha nincs megfelelő találat, akkor írja ki azt, hogy „Nincs a feltételnek megfelelő szoba”.

DELIMITER //
CREATE PROCEDURE szobakAtlagEletkor(keresettEletkor INT)
BEGIN
    SELECT szobaszam, AVG(vendegek.eletkor) as "átlagos életkor"
    FROM szobak INNER JOIN foglalasok ON szobak.id = foglalasok.szobaId INNER JOIN vendegek ON foglalasok.vendegId = vendegek.id
    GROUP BY szobaszam 
    HAVING ABS(AVG(vendegek.eletkor) - keresettEletkor) <= 2;
END; //
DELIMITER;

CALL szobakAtlagEletkor(50);

--6.Készíts tárolt függvényt, amelynek paraméterében megadható egy hónap sorszáma, majd megszámolja, hogy abban a hónapban az átlagos ár felett mennyi alkalommal foglaltak! Az átlagos ár kiszámításához készíthetsz segítségképpen egy tárolt függvényt, vagy használhatsz allekérdezést is!

DELIMITER //
CREATE FUNCTION foglalasokFelettiAr(honap INT) RETURNS INT
BEGIN
    DECLARE db INT;
    SELECT COUNT(*) INTO db FROM foglalasok INNER JOIN szobak ON foglalasok.szobaId = szobak.id WHERE MONTH(foglalasok.datum) = honap AND szobak.ar > (SELECT AVG(ar) FROM szobak);
    RETURN db;
END; //
DELIMITER;
 
SELECT foglalasokFelettiAr(1)


--7.	Készíts tárolt eljárást, amely az utolsó foglalás dátumát, a vendég nevét, és a szobaszámot írja ki úgy, hogy ha több ugyanilyen dátumú foglalás is van, mindegyik megjelenik!

DELIMITER //
CREATE PROCEDURE utolsoFoglalasok()
BEGIN
    SELECT foglalasok.datum, vendegek.nev, szobak.szobaszam FROM foglalasok INNER JOIN vendegek ON foglalasok.vendegId = vendegek.id INNER JOIN szobak ON foglalasok.szobaId = szobak.id
    WHERE foglalasok.datum = (SELECT MAX(datum) FROM foglalasok);
END; //
DELIMITER;

CALL utolsoFoglalasok()