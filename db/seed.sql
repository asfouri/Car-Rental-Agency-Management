-- AutoLoc demo seed for MySQL 8 and MariaDB. Import car_rental_schema.sql first.
-- This file loads the catalogue, accounts, maintenance, rentals and invoices
-- in one transaction. Existing users are preserved. Re-importing is a no-op.
-- Demo logins (password Password123!):
--   admin@autoloc.ma, agent1@autoloc.ma, client1@exemple.ma
USE car_rental_agency;
SET NAMES utf8mb4;

DROP PROCEDURE IF EXISTS autoloc_apply_demo_seed;
DELIMITER //
CREATE PROCEDURE autoloc_apply_demo_seed()
demo_seed: BEGIN
    DECLARE empty_catalogue BOOLEAN;
    DECLARE seed_customer BIGINT;
    DECLARE seed_agent BIGINT;
    DECLARE week_index INT DEFAULT 0;
    DECLARE category INT;
    DECLARE slot INT;
    DECLARE weekly_count INT;
    DECLARE vehicle_offset INT;
    DECLARE fleet_size INT;
    DECLARE vehicle BIGINT;
    DECLARE customer BIGINT;
    DECLARE agent BIGINT;
    DECLARE reservation BIGINT;
    DECLARE rental BIGINT;
    DECLARE item BIGINT;
    DECLARE mileage INT;
    DECLARE day_offset INT;
    DECLARE rental_days INT;
    DECLARE late_days INT;
    DECLARE current_monday DATE;
    DECLARE week_start DATE;
    DECLARE pickup_day DATE;
    DECLARE planned_return DATE;
    DECLARE actual_return DATE;
    DECLARE return_time DATETIME;
    DECLARE daily_rate DECIMAL(10,2);
    DECLARE equipment_price DECIMAL(10,2);
    DECLARE rental_total DECIMAL(12,2);
    DECLARE extras DECIMAL(12,2);
    DECLARE late_fee DECIMAL(12,2);
    DECLARE subtotal DECIMAL(12,2);
    DECLARE vat DECIMAL(12,2);
    DECLARE vat_rate DECIMAL(5,2);
    DECLARE late_rate DECIMAL(6,2);
    DECLARE currency CHAR(3);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        DROP TEMPORARY TABLE IF EXISTS autoloc_demo_profiles, autoloc_demo_user_ids, autoloc_demo_users;
        RESIGNAL;
    END;

    START TRANSACTION;
    IF (SELECT COUNT(*) FROM roles WHERE code IN ('ADMIN', 'AGENT', 'CUSTOMER')) <> 3
        OR NOT EXISTS (SELECT 1 FROM app_settings WHERE id = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Import car_rental_schema.sql first';
    END IF;

    IF EXISTS (SELECT 1 FROM invoices WHERE invoice_number LIKE 'AUTOLOC-DEMO-%' LIMIT 1) THEN
        COMMIT;
        SELECT 'AutoLoc demo data is already installed.' AS seed_status;
        LEAVE demo_seed;
    END IF;

    SET empty_catalogue = NOT EXISTS (SELECT 1 FROM vehicle_categories LIMIT 1)
        AND NOT EXISTS (SELECT 1 FROM equipment LIMIT 1)
        AND NOT EXISTS (SELECT 1 FROM vehicles LIMIT 1);

    CREATE TEMPORARY TABLE autoloc_demo_users LIKE users;
    CREATE TEMPORARY TABLE autoloc_demo_user_ids (
        seed_id BIGINT NOT NULL PRIMARY KEY,
        user_id BIGINT NOT NULL UNIQUE
    ) ENGINE=InnoDB;


    -- 4. Demo staff slots: one administrator and four agents
    INSERT INTO autoloc_demo_users (id, first_name, last_name, email, password_hash, phone, is_active, created_at, updated_at) VALUES
        (1, 'Admin', 'AutoLoc', 'admin@autoloc.ma', '$2a$10$8rFB9Uzg/tERyA3m8V772.J91BDkTu7G7n9Uojhs2EnLsSCVpJO4O', '07 29 40 60 07', TRUE, '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
        (2, 'Samir', 'Ouali', 'agent1@autoloc.ma', '$2a$10$JfpMq7MR9lD1czHZgucIie4qPSgOajQPlWVBk5re0pAu99BhO/OBe', '07 54 29 20 59', TRUE, '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
        (3, 'Leila', 'Mernissi', 'agent2@autoloc.ma', '$2a$10$7xtOemdzS1IHxSX/ZcBiUODcSD0ayjUv9NrbSNotTTDHPU680EwlO', '06 69 03 87 15', TRUE, '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
        (4, 'Driss', 'Benkirane', 'agent3@autoloc.ma', '$2a$10$172Z68.xRYFDYHkJiYu3OeWOb/AENwyWvoUPm4JL2bl6kmVHWYLEu', '06 39 90 19 20', TRUE, '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
        (5, 'Souad', 'Rahmouni', 'agent4@autoloc.ma', '$2a$10$XS/SSYhd54/IDa9GPAP/g.Zl/cEqDSRyADFV./XkBAiIwoSMCnUia', '06 97 21 80 02', FALSE, '2024-09-02 09:00:00', '2024-09-02 09:00:00');
    -- 5. Demo customer slots
    INSERT INTO autoloc_demo_users (id, first_name, last_name, email, password_hash, phone, is_active, created_at, updated_at) VALUES
        (6, 'Chaimae', 'Bouzidi', 'client1@exemple.ma', '$2a$10$/.DAl/V34sul/cXKr5xs/.39pAM6nguUl76yJHiQx2iHOmYIpLOmm', '07 88 72 14 95', TRUE, '2025-08-08 20:49:00', '2025-08-08 20:49:00'),
        (7, 'Yasmine', 'Naciri', 'client2@exemple.ma', '$2a$10$aGEqEqp7Di2NG2B18dfRRu3FfRRKZhHFSSfdlCOqpDLs.hAY2aOFW', '07 52 17 56 56', TRUE, '2024-09-24 21:10:00', '2024-09-24 21:10:00'),
        (8, 'Nour', 'Ouazzani', 'nour.ouazzani@exemple.ma', '$2a$10$M0euqTy14jnY66mQDSUq1OnHXWMo9FNxTy6uqSU6UDTKwdr.R4CrW', '07 17 02 63 75', TRUE, '2024-09-20 13:43:00', '2024-09-20 13:43:00'),
        (9, 'Chaimae', 'Haddad', 'chaimae.haddad@exemple.ma', '$2a$10$1KBooochcLLHIWVb1yKd/O9jaVjjk/oNfQgY8t8ijljZ3MAvgY0QG', '06 28 04 97 40', TRUE, '2024-09-25 16:36:00', '2024-09-25 16:36:00'),
        (10, 'Nabil', 'Filali', 'nabil.filali2@exemple.ma', '$2a$10$TSiwPsbJHvb1yf.SyZuPHuAiy0CnM1hjAcWZQ3jEbVHRWktAI4W6e', '06 85 93 29 44', TRUE, '2024-09-25 18:07:00', '2024-09-25 18:07:00'),
        (11, 'Fatima Zahra', 'El Ouardi', 'fatimazahra.elouardi@exemple.ma', '$2a$10$zG4M1iM4dqJviw/xHHEiSOFbPcxZPVTLbLgkl2BIr3iIE30F4xzY.', '06 81 18 58 19', TRUE, '2024-10-05 13:13:00', '2024-10-05 13:13:00'),
        (12, 'Asmae', 'El Mansouri', 'asmae.elmansouri@exemple.ma', '$2a$10$5Th.bYa2pEWK3Vmc4Kdv3OxnI6i0zWxYhjRnbmBCxJHQqLevcqI9K', '06 34 86 49 32', TRUE, '2024-10-07 12:37:00', '2024-10-07 12:37:00'),
        (13, 'Zakaria', 'Bouzidi', 'zakaria.bouzidi2@exemple.ma', '$2a$10$hZ0BBStA9MrmXP6PoqDRy.YYb2pQyK4oapH5lZT0A5GVqAyxtEXVu', '06 67 57 78 05', TRUE, '2024-10-07 15:17:00', '2024-10-07 15:17:00'),
        (14, 'Asmae', 'Alaoui', 'asmae.alaoui@exemple.ma', '$2a$10$w/nSmkfBd/5pMeBrJC/rP.S2/950Hpma6eN1ffETgdCaQtoR4.K0i', '06 94 03 39 08', TRUE, '2024-10-08 13:12:00', '2024-10-08 13:12:00'),
        (15, 'Rim', 'Tahiri', 'rim.tahiri@exemple.ma', '$2a$10$0l0S6UZIRLsmIWoXvqLQ0.OsHfDFWNwlqjVfT.nR/Q4J14iQjsv32', '06 32 58 98 58', TRUE, '2024-10-12 20:40:00', '2024-10-12 20:40:00'),
        (16, 'Othmane', 'Bouzidi', 'othmane.bouzidi@exemple.ma', '$2a$10$.WEIQWCURlqmfpeVrUnSIe53hNqmUQoQa.muW2LibwlUGnHNi0K4e', '07 25 76 15 46', TRUE, '2024-10-13 14:05:00', '2024-10-13 14:05:00'),
        (17, 'Nabil', 'Filali', 'nabil.filali@exemple.ma', '$2a$10$523z9HxTmgg3qVfRY.L8ruIEmju0jizgFbfZ7U12plfG51jgCHei6', '06 89 73 30 40', TRUE, '2024-10-14 14:34:00', '2024-10-14 14:34:00'),
        (18, 'Hicham', 'El Ouardi', 'hicham.elouardi@exemple.ma', '$2a$10$vaaTEQR.BL46i1lfKUQi1OkdvkhUZ5xKVnxQGxo2jtDM1CGCI1G1m', '07 21 83 81 88', TRUE, '2024-10-16 12:23:00', '2024-10-16 12:23:00'),
        (19, 'Soufiane', 'Bennani', 'soufiane.bennani@exemple.ma', '$2a$10$dJvAn7oXq4CTW28znMiPMeXChLjfgvWHCoryhoTTsZozmInlPaAOa', '07 96 38 71 80', TRUE, '2024-10-19 11:46:00', '2024-10-19 11:46:00'),
        (20, 'Hamza', 'Tazi', 'hamza.tazi@exemple.ma', '$2a$10$tgWMliG8a5NLhbdZ9C7a..ur.Cxoug3pSxXtuyDpoZ5pbH9qheWIq', '06 83 97 43 14', TRUE, '2024-10-20 12:22:00', '2024-10-20 12:22:00'),
        (21, 'Laila', 'Berrada', 'laila.berrada@exemple.ma', '$2a$10$IuoamnphFtmvKJSjPPE7AeQ/i12lD01cwSS62FWMTTskbC0GdQWSa', '06 70 64 23 68', TRUE, '2024-10-20 18:16:00', '2024-10-20 18:16:00'),
        (22, 'Ghita', 'Alaoui', 'ghita.alaoui@exemple.ma', '$2a$10$4Q6cjM3T6ez7MUWtDmslcuZE.QTxpPS0I4KHYaquPnxsMd0nqdB5m', '07 66 80 46 31', TRUE, '2024-10-20 21:20:00', '2024-10-20 21:20:00'),
        (23, 'Mohamed', 'Zouhair', 'mohamed.zouhair@exemple.ma', '$2a$10$f2IGXFXD9ThISr5mQ2xKGOXUg2tKhXG6waGAr3NuUcwKCGoX/moXa', '06 69 55 06 58', TRUE, '2024-10-25 20:21:00', '2024-10-25 20:21:00'),
        (24, 'Nour', 'Berrada', 'nour.berrada@exemple.ma', '$2a$10$wNysPo14CBIoygqJkT61B.q43eU2IIzUbG1Yb5jmxMDq38BRYbUO2', '06 84 25 46 26', TRUE, '2024-10-31 09:15:00', '2024-10-31 09:15:00'),
        (25, 'Salma', 'Kettani', 'salma.kettani@exemple.ma', '$2a$10$bGOC.TyvlCQZ60xjdiwKpOCh.jpXzqiqblLKtXMVp8.sBBsPb8/4e', '06 46 24 86 00', TRUE, '2024-11-10 18:22:00', '2024-11-10 18:22:00'),
        (26, 'Karim', 'Alaoui', 'karim.alaoui@exemple.ma', '$2a$10$CDsYDBlSidiflJDmepOVPu8VtsLkAHeDcNKuVK2bZDcA2XoJMUmQm', '06 13 19 17 46', TRUE, '2024-11-12 10:52:00', '2024-11-12 10:52:00'),
        (27, 'Yasmine', 'El Khatib', 'yasmine.elkhatib@exemple.ma', '$2a$10$cG1j/p4zGInaVklMTaIs5eFsctcjkyjpNkOwmJg1sBn9FVaNuoUQu', '07 83 31 44 43', TRUE, '2024-11-16 14:18:00', '2024-11-16 14:18:00'),
        (28, 'Meryem', 'Bennani', 'meryem.bennani@exemple.ma', '$2a$10$1pcRdhEimsLK9B7IW8dWZe0CXrB2kDgC0k64aPMvlb1pNRubQoMFW', '06 90 68 73 12', TRUE, '2024-11-19 12:31:00', '2024-11-19 12:31:00'),
        (29, 'Yasmine', 'Benjelloun', 'yasmine.benjelloun@exemple.ma', '$2a$10$s.HnpzewCts8PTW.oxsdAe7753KWy852.MfzKLUV20YpbBSUYvwnK', '07 28 51 67 56', FALSE, '2024-11-19 12:44:00', '2024-11-19 12:44:00'),
        (30, 'Hicham', 'Rami', 'hicham.rami@exemple.ma', '$2a$10$wVZ54qzpZUEVT0CFh8C9KuaF1Fwcmi0itfcjNcKuj3ouCewvSCsMe', '06 28 16 58 50', TRUE, '2024-11-19 14:56:00', '2024-11-19 14:56:00'),
        (31, 'Asmae', 'El Ouardi', 'asmae.elouardi@exemple.ma', '$2a$10$e3c11DOzzKeH00xWMIrRL.m0o8SyFPDa4q5rLY59VdvYB7MbKPqTW', '07 38 87 46 29', TRUE, '2024-11-23 14:57:00', '2024-11-23 14:57:00'),
        (32, 'Soufiane', 'Alaoui', 'soufiane.alaoui@exemple.ma', '$2a$10$C/PtfuCCQ.tjG2OnZYpKVuJsw58tKOkUDWbtxBCmM1TKkQm0hF2ka', '07 38 40 56 75', TRUE, '2024-11-25 18:19:00', '2024-11-25 18:19:00'),
        (33, 'Youssef', 'Benali', 'youssef.benali@exemple.ma', '$2a$10$JJ0jwanTnmxnEju5WKFAKOZMaUgdSNxS5xbqbzX.1k8q5NeWf6dPy', '07 31 35 91 46', TRUE, '2024-11-29 11:48:00', '2024-11-29 11:48:00'),
        (34, 'Hamza', 'Kettani', 'hamza.kettani@exemple.ma', '$2a$10$FIPwPvPaUEez453CydH8aOmaSYoQ9V8sPBQNmXb4ByIg7FkE09fS2', '07 29 64 39 29', TRUE, '2024-11-29 11:55:00', '2024-11-29 11:55:00'),
        (35, 'Imane', 'Amrani', 'imane.amrani@exemple.ma', '$2a$10$ZbiTtLMmmdijQXBsGTxU0uymZlUT77OxiL0HliFfyln6oYoPVmtPm', '06 84 41 76 38', TRUE, '2024-12-01 18:38:00', '2024-12-01 18:38:00'),
        (36, 'Oumaima', 'Berrada', 'oumaima.berrada@exemple.ma', '$2a$10$5snIZGDI98f1lN4TcBP8ru/fczTeIs6QprrYTRAOq5z/zQs27uiwy', '07 73 90 49 28', TRUE, '2024-12-02 13:39:00', '2024-12-02 13:39:00'),
        (37, 'Saad', 'Tahiri', 'saad.tahiri@exemple.ma', '$2a$10$da5uCJg0JX9uL5rNoQlaCOGgUhAVloDFE/1IJqlxgbWE0Em48hf6q', '06 75 83 77 58', TRUE, '2024-12-07 11:26:00', '2024-12-07 11:26:00'),
        (38, 'Othmane', 'Ouazzani', 'othmane.ouazzani@exemple.ma', '$2a$10$AY.Rf71ngkOOrn47H5f9WeEoSq8W1vr6tsUGWFzxvp4VcXw47WIlO', '07 72 81 04 08', TRUE, '2024-12-10 19:17:00', '2024-12-10 19:17:00'),
        (39, 'Omar', 'Kettani', 'omar.kettani@exemple.ma', '$2a$10$qi3aM4/FBxn/YqQDFqNW9.s52rH.mDRMwcMZJpTXWcT0Jl2LbBdKm', '07 68 98 28 24', TRUE, '2024-12-12 14:46:00', '2024-12-12 14:46:00'),
        (40, 'Saad', 'Tahiri', 'saad.tahiri2@exemple.ma', '$2a$10$sHqzlRhzImtTySIVbHR6H.8Gi9XkmK4WqSF/5ORM.x8Y4TBRDB8xe', '06 45 26 80 27', TRUE, '2024-12-13 16:03:00', '2024-12-13 16:03:00'),
        (41, 'Aya', 'Tahiri', 'aya.tahiri@exemple.ma', '$2a$10$2u3jK3wgDXJ7A7WPpdW/MuiXIaDKkWfI5U25EepCXhQF3WI7Qavau', '06 69 21 48 21', TRUE, '2024-12-13 17:39:00', '2024-12-13 17:39:00'),
        (42, 'Anas', 'Haddad', 'anas.haddad@exemple.ma', '$2a$10$XnFAcAkY2t10igA1b9ITp.hBSFkNtxDvldqkebg09mxr7jHiTSGAS', '06 80 14 00 22', TRUE, '2024-12-19 09:01:00', '2024-12-19 09:01:00'),
        (43, 'Hicham', 'Fassi', 'hicham.fassi@exemple.ma', '$2a$10$DNRDvIoNVJHjSSFeBhzBt.McTseAZm8uSLCp4wKTVXWohmxBKljWO', '07 63 37 07 77', TRUE, '2024-12-24 12:04:00', '2024-12-24 12:04:00'),
        (44, 'Khadija', 'Fassi', 'khadija.fassi@exemple.ma', '$2a$10$KWjjSynD/Sf1ptQ.NSIjEeG4IWjy5qPP6M8t4p0nrhrTHMP7.Esru', '06 19 11 87 78', TRUE, '2024-12-26 19:02:00', '2024-12-26 19:02:00'),
        (45, 'Kenza', 'Chraibi', 'kenza.chraibi@exemple.ma', '$2a$10$dlHmB8fxvE1Pa5CySU2Ke.DqljwAANWwkJRxSZACnG.mGP0qoF7bO', '07 74 24 92 04', TRUE, '2024-12-29 20:23:00', '2024-12-29 20:23:00'),
        (46, 'Zakaria', 'Tazi', 'zakaria.tazi@exemple.ma', '$2a$10$z.YqYlNPhTmgfnRyB19pFOiMppI5NEz.jS/yGyqKmWbTW78ECie5m', '07 58 82 11 27', TRUE, '2024-12-30 16:28:00', '2024-12-30 16:28:00'),
        (47, 'Hicham', 'Benali', 'hicham.benali@exemple.ma', '$2a$10$2BjH9M5s1BweJ3EvBz0XNOo5KHcsKCHaCFEaWmUYS.BNL1H2.XDZi', '07 51 94 13 10', TRUE, '2025-01-05 17:54:00', '2025-01-05 17:54:00'),
        (48, 'Kenza', 'Filali', 'kenza.filali@exemple.ma', '$2a$10$Hzh5TdTsj2UxsWXFs.a9g.pGfXdgo5OLhFcGqIIg6W8OSZ3v3QpDK', '07 63 63 03 31', TRUE, '2025-01-06 19:31:00', '2025-01-06 19:31:00'),
        (49, 'Nour', 'Cherkaoui', 'nour.cherkaoui@exemple.ma', '$2a$10$cpWo6N3ILoCkgHzslSVe5unAzV0S7YsLtvZsJDxtycv2tVfTQmP2K', '07 23 87 15 07', TRUE, '2025-01-11 12:39:00', '2025-01-11 12:39:00'),
        (50, 'Laila', 'Belkadi', 'laila.belkadi@exemple.ma', '$2a$10$BG9BpSNQlcA.Yrsne8tNp.VaZZXn7snZ72GR1gdigev6sIYYli4Dm', '06 49 47 13 31', TRUE, '2025-01-13 18:08:00', '2025-01-13 18:08:00'),
        (51, 'Ghita', 'Cherkaoui', 'ghita.cherkaoui@exemple.ma', '$2a$10$zC.4qs7pHBPZAN2IGBm72.1o089pDgkKE6oNtWdO87IAxqOZ4iyA.', '07 14 16 59 38', TRUE, '2025-01-17 20:14:00', '2025-01-17 20:14:00'),
        (52, 'Hicham', 'Saidi', 'hicham.saidi@exemple.ma', '$2a$10$k/dK9NNa69nTJluNvotONuvuAAbzPjDfPBG99WpaX9lZJUJqozFri', '07 16 28 01 06', TRUE, '2025-01-23 09:00:00', '2025-01-23 09:00:00'),
        (53, 'Khadija', 'El Khatib', 'khadija.elkhatib2@exemple.ma', '$2a$10$BUW6Z6G.7VH4M2YuY1jmjeroxcHkC0pWoOodwer8WaF3y3//3baSe', '07 30 15 23 83', TRUE, '2025-01-23 13:27:00', '2025-01-23 13:27:00'),
        (54, 'Yasmine', 'Tazi', 'yasmine.tazi@exemple.ma', '$2a$10$9x7hdgSqS3YFQXNtEeD08.h5zEr1Ywvn5HomaxdKqlAGwnxo31c7C', '07 12 44 75 20', TRUE, '2025-01-23 16:00:00', '2025-01-23 16:00:00'),
        (55, 'Amine', 'Belkadi', 'amine.belkadi@exemple.ma', '$2a$10$CFoV93ehjAnTaRhbpKHHc.SRrpMWPh.ezI2JhNw9DAY7e1m70X5Mm', '07 53 31 12 04', TRUE, '2025-01-24 13:06:00', '2025-01-24 13:06:00'),
        (56, 'Aya', 'Fassi', 'aya.fassi@exemple.ma', '$2a$10$OtCTuTFOBlTqJFOiyMYoxO5NHRm4flDj21WDqGz8dpog0TmKW1/4W', '07 38 04 24 29', TRUE, '2025-01-26 11:25:00', '2025-01-26 11:25:00'),
        (57, 'Khalid', 'Benjelloun', 'khalid.benjelloun@exemple.ma', '$2a$10$ECwEIlJmrfBArIusFo6tN.tjMZtPzctpr2rWKMwKvEOPf0N2pgQ7S', '07 76 55 42 49', TRUE, '2025-01-26 13:25:00', '2025-01-26 13:25:00'),
        (58, 'Soufiane', 'Haddad', 'soufiane.haddad@exemple.ma', '$2a$10$5g/9xkQKXq1ZY.15wN4aj.2Ef37.Cb.HZm/WkJqT42ebedilNAcIW', '06 93 37 50 73', TRUE, '2025-01-29 16:55:00', '2025-01-29 16:55:00'),
        (59, 'Laila', 'Lahlou', 'laila.lahlou@exemple.ma', '$2a$10$4xlLuqAQdvbnCL7zncR8C.jmYFmUvSGY0rKd0r8Np9D9Hej8q4CAS', '06 16 50 75 42', TRUE, '2025-01-30 15:04:00', '2025-01-30 15:04:00'),
        (60, 'Chaimae', 'Tahiri', 'chaimae.tahiri@exemple.ma', '$2a$10$.Upsg5dCuRdGFCuEvnHIGO7mEcrshTE4XT3z.isIW9fnMi4Yu4X3u', '07 68 37 98 16', TRUE, '2025-02-03 16:00:00', '2025-02-03 16:00:00'),
        (61, 'Ilyas', 'Fassi', 'ilyas.fassi2@exemple.ma', '$2a$10$l.d8MFwr/2OuWSjN0pePcu5SB/XaZNtzBV9DsvekdDZuDBAHOZLDq', '07 24 82 34 38', TRUE, '2025-02-04 09:30:00', '2025-02-04 09:30:00'),
        (62, 'Meryem', 'Moussaoui', 'meryem.moussaoui2@exemple.ma', '$2a$10$4ADkSIrbA68E6P2JxotgKuryNY75IP9fVb5dkJGYkQ6ERMcu.HwKq', '07 96 59 78 77', TRUE, '2025-02-04 09:44:00', '2025-02-04 09:44:00'),
        (63, 'Imane', 'Hajji', 'imane.hajji@exemple.ma', '$2a$10$LUmY184aBLJXc3aQC1bQa.ZHrQYg97lnQ8XaCStut4eOT54.TUfgO', '07 37 48 19 09', TRUE, '2025-02-05 10:29:00', '2025-02-05 10:29:00'),
        (64, 'Asmae', 'Kettani', 'asmae.kettani@exemple.ma', '$2a$10$TuvFZ4nJr1HSiB6EhS.JRO3NavD4didj.T8UJ9NnXNzW0LGiqDNiG', '07 75 54 00 97', TRUE, '2025-02-10 21:45:00', '2025-02-10 21:45:00'),
        (65, 'Khadija', 'Lahlou', 'khadija.lahlou@exemple.ma', '$2a$10$zGn8qshTp86/.uAr2qgHe.FGBOqa9g4iwkz5eePcIpVXjMa04boL6', '06 33 75 05 81', TRUE, '2025-02-13 18:48:00', '2025-02-13 18:48:00'),
        (66, 'Amine', 'Filali', 'amine.filali@exemple.ma', '$2a$10$dkQfy8BWVFbsZwLw2OedOuq/grMNhVe4qVZESC44hcRAvf8f7DRle', '06 69 45 64 11', TRUE, '2025-02-14 12:06:00', '2025-02-14 12:06:00'),
        (67, 'Meryem', 'El Ouardi', 'meryem.elouardi@exemple.ma', '$2a$10$guvrlLnhMDUDv2ZHNvXp9ek1uRJP0yei15tMLwfKeIGpU5K44zFx6', '06 78 69 53 17', TRUE, '2025-02-15 13:42:00', '2025-02-15 13:42:00'),
        (68, 'Sara', 'Amrani', 'sara.amrani@exemple.ma', '$2a$10$NzQZL0Sl7luKhHlIHp0pteeEFQvlVPR1RzxZ0DDrhwdSxxY5SWDdK', '07 25 99 58 90', TRUE, '2025-02-18 21:47:00', '2025-02-18 21:47:00'),
        (69, 'Soufiane', 'Belkadi', 'soufiane.belkadi@exemple.ma', '$2a$10$/tPTUx5DZDCc3fiv3mm73.64ILAGIwSwrkBRR7ACSpBhHGuvP/wIS', '07 11 24 51 23', TRUE, '2025-02-19 12:27:00', '2025-02-19 12:27:00'),
        (70, 'Hicham', 'El Amrani', 'hicham.elamrani@exemple.ma', '$2a$10$W6Brl3boloqwPBCCippToOmb4IWAhwBUcgT9sgaKbxbnU8F2Vhfr6', '06 73 26 79 27', TRUE, '2025-02-21 08:00:00', '2025-02-21 08:00:00'),
        (71, 'Nadia', 'Alaoui', 'nadia.alaoui@exemple.ma', '$2a$10$TjvjTYrHFxxvjU.36pJam.BC777go3DJMaGIh9clqAD6xcMoKeO9.', '07 55 73 55 63', TRUE, '2025-02-21 20:04:00', '2025-02-21 20:04:00'),
        (72, 'Anas', 'Haddad', 'anas.haddad2@exemple.ma', '$2a$10$8AsS4MHiHUCHdBPRL4LkvuK81a03t0ZBAfg7EcVE9YiOm/dlWgllC', '06 51 53 34 23', TRUE, '2025-02-22 17:01:00', '2025-02-22 17:01:00'),
        (73, 'Zakaria', 'Lahlou', 'zakaria.lahlou@exemple.ma', '$2a$10$IckLQ5jJXuV6mbbCMIu0ZOHPsicpWaM5ZpoQ1lpeQx.hjsh7cNX6m', '06 60 04 65 70', TRUE, '2025-02-23 20:40:00', '2025-02-23 20:40:00'),
        (74, 'Aya', 'Hajji', 'aya.hajji@exemple.ma', '$2a$10$RmLjpWTcTff0/bv0zSg/Uu0TQmSMlHB23Ts77X4v3ZLEQx4Cc3g9m', '07 40 17 86 81', TRUE, '2025-02-28 19:41:00', '2025-02-28 19:41:00'),
        (75, 'Khadija', 'Tahiri', 'khadija.tahiri@exemple.ma', '$2a$10$YHeEXYshNg2DhV.CFgYIB.waP5vQHSTfI2mrZAJlgYejZTgctOyPu', '06 28 86 86 07', TRUE, '2025-02-28 19:57:00', '2025-02-28 19:57:00'),
        (76, 'Zakaria', 'Moussaoui', 'zakaria.moussaoui@exemple.ma', '$2a$10$MLg.ey7sYiurjJH3KLzJ8eX3T3kBwkgAVUBdhfsTNRWj2Mu1dfokm', '06 26 98 18 26', TRUE, '2025-03-02 16:05:00', '2025-03-02 16:05:00'),
        (77, 'Khalid', 'Bouzidi', 'khalid.bouzidi@exemple.ma', '$2a$10$/./NPvoR1R3IQPv8WQxaiO3/X71BFAm.en5UiWTEHrg1BiqCxGHNm', '07 61 99 73 68', TRUE, '2025-03-05 08:23:00', '2025-03-05 08:23:00'),
        (78, 'Hiba', 'Berrada', 'hiba.berrada@exemple.ma', '$2a$10$zEKxgX3IoL1.ovu09tLuwu2mck6yn0bpZnxQHW3dumZEHMdOLqX/.', '07 46 75 08 89', TRUE, '2025-03-06 19:46:00', '2025-03-06 19:46:00'),
        (79, 'Meryem', 'Cherkaoui', 'meryem.cherkaoui@exemple.ma', '$2a$10$4NZlYjeVKEcuUu1cI2CUGeZi.sAEgVoqUFiWzpmyXR1DsUOgjXexS', '07 47 41 44 97', TRUE, '2025-03-07 21:22:00', '2025-03-07 21:22:00'),
        (80, 'Salma', 'Belkadi', 'salma.belkadi@exemple.ma', '$2a$10$YAEuM50kZMPMVBJAFMleVOZpIaKMzvbZtdDr/MUklCbclECaluVE2', '07 99 23 21 72', TRUE, '2025-03-09 19:46:00', '2025-03-09 19:46:00'),
        (81, 'Asmae', 'Tahiri', 'asmae.tahiri@exemple.ma', '$2a$10$h7so1CSaWt5/EAYf.rBX3e0HJGKQp2P8Qza7W6.mDHvmaY3zTTddm', '06 22 59 90 37', TRUE, '2025-03-17 08:55:00', '2025-03-17 08:55:00'),
        (82, 'Reda', 'Berrada', 'reda.berrada@exemple.ma', '$2a$10$IvAeMeExgMkOk2drj9I80ekdHU3VPptfbOtqnmpR2wwKOoXDnjHSu', '07 35 31 38 92', TRUE, '2025-03-27 17:49:00', '2025-03-27 17:49:00'),
        (83, 'Imane', 'Tahiri', 'imane.tahiri@exemple.ma', '$2a$10$EVia/Ae3mnTZTkm09yqo5.vL1qm9tWMDs86EPCzSveA9duJbuySfS', '07 73 01 52 20', TRUE, '2025-03-29 15:22:00', '2025-03-29 15:22:00'),
        (84, 'Rayane', 'Kettani', 'rayane.kettani@exemple.ma', '$2a$10$0aEqj5UvRpe2eG5jrgcHpeS/oGLZ/TeT6ZMH/oxtInWK4dtIeEzbG', '07 89 31 52 90', TRUE, '2025-03-30 20:59:00', '2025-03-30 20:59:00'),
        (85, 'Rim', 'Cherkaoui', 'rim.cherkaoui@exemple.ma', '$2a$10$L/CCIZzu6Gz94KRjkXFTz.Tp7bhs39fVXrM2edlp8aAB7NLDog/.u', '06 66 99 03 23', TRUE, '2025-04-01 19:18:00', '2025-04-01 19:18:00'),
        (86, 'Sara', 'Haddad', 'sara.haddad@exemple.ma', '$2a$10$SFqyg/II8GhYZRmHg.IdQuzDIDCceerWgKedZjwiwyuB7ucl32L2q', '07 10 29 94 33', TRUE, '2025-04-06 14:04:00', '2025-04-06 14:04:00'),
        (87, 'Oumaima', 'Kettani', 'oumaima.kettani@exemple.ma', '$2a$10$YQjj00HpLRfPiAde13obz.qRZvSXRqFf5S1ihpCgBM8SL4Xmg6Abq', '07 48 61 04 49', TRUE, '2025-04-07 15:56:00', '2025-04-07 15:56:00'),
        (88, 'Meryem', 'Moussaoui', 'meryem.moussaoui3@exemple.ma', '$2a$10$RSpVu/IqYNLCFvg6aLmmjeAD5YdJxfRcJPJN1zn8qmE04HsoFRtXm', '07 84 16 03 25', TRUE, '2025-04-09 12:52:00', '2025-04-09 12:52:00'),
        (89, 'Yasmine', 'Berrada', 'yasmine.berrada@exemple.ma', '$2a$10$Bd80O1zQTmmJBueFTJRHFO6K0kJUVwTVZCGHREdCjqzwRspoYhfWq', '07 32 49 90 24', TRUE, '2025-04-10 13:51:00', '2025-04-10 13:51:00'),
        (90, 'Nabil', 'El Amrani', 'nabil.elamrani@exemple.ma', '$2a$10$I3NlF4XK.94ys2MZAO/RjOyw/mKcu0wsr5f/zYG7OYupxAMyJtfPa', '07 27 17 84 46', TRUE, '2025-04-11 16:39:00', '2025-04-11 16:39:00'),
        (91, 'Karim', 'Moussaoui', 'karim.moussaoui@exemple.ma', '$2a$10$Xcu7M/FXohnpmdthCf64bu3XtaHnfFs0rvJgDs5lOHbvN/CSC3vva', '06 92 43 04 04', TRUE, '2025-04-12 21:36:00', '2025-04-12 21:36:00'),
        (92, 'Nour', 'Idrissi', 'nour.idrissi@exemple.ma', '$2a$10$CR8YKrKB3MJv1GNuE88gF.o2Stq7dJmNB9nXx5nlK9UU7cFbRfUFC', '06 72 82 85 91', TRUE, '2025-04-19 18:35:00', '2025-04-19 18:35:00'),
        (93, 'Hicham', 'Ouazzani', 'hicham.ouazzani@exemple.ma', '$2a$10$GlemFjCtkpRQN9mNiS.zzOQjIPo5yCV/g9uAN0PjgjOtEyAD5tceG', '07 90 24 16 87', TRUE, '2025-04-21 12:21:00', '2025-04-21 12:21:00'),
        (94, 'Nour', 'Tahiri', 'nour.tahiri2@exemple.ma', '$2a$10$Wms1rlczIO1hDWuLracCVuhrBz0zENVBv8vpEm4O/Q6/OqOzhwwGS', '07 98 75 47 69', TRUE, '2025-04-23 15:40:00', '2025-04-23 15:40:00'),
        (95, 'Yasmine', 'Fassi', 'yasmine.fassi@exemple.ma', '$2a$10$D3ICWjMnAgB5RTWeDd2h/OB3Uz3HCMpIGXuxyWgIfcfywM4P8yUom', '07 59 16 72 34', TRUE, '2025-04-24 15:16:00', '2025-04-24 15:16:00'),
        (96, 'Nadia', 'Kettani', 'nadia.kettani@exemple.ma', '$2a$10$2f1hSEO7DNGxFl8jgKiGcuTZJz0gdjy2wHU8nIzu6ZrmMvaNwFY8m', '06 27 28 45 48', TRUE, '2025-04-26 20:04:00', '2025-04-26 20:04:00'),
        (97, 'Hamza', 'Zouhair', 'hamza.zouhair@exemple.ma', '$2a$10$7E.UibBcrUAxcTqlZCdKVuXwllrOUqfQGSmiLl4VgNBQAWVofbcu2', '07 44 37 63 92', TRUE, '2025-04-29 13:18:00', '2025-04-29 13:18:00'),
        (98, 'Khadija', 'Moussaoui', 'khadija.moussaoui@exemple.ma', '$2a$10$ydQyalpV2Vop7AhOsDxywe2f8t3qPwWr3XBVI69bEk11nGTMqPndy', '06 68 61 84 32', TRUE, '2025-04-30 21:03:00', '2025-04-30 21:03:00'),
        (99, 'Hiba', 'Rami', 'hiba.rami@exemple.ma', '$2a$10$A4sBXPvYHMDPxftwlooz3.AoI4aLNzs7B25rw5SO2n7OA55Or097m', '06 55 61 43 45', TRUE, '2025-05-04 19:05:00', '2025-05-04 19:05:00'),
        (100, 'Khadija', 'Haddad', 'khadija.haddad@exemple.ma', '$2a$10$2aSwxfJjjGUStTpvyGzOUOIASWs5v0HgsYIfoYWEOfXS4qgE6wgV.', '06 72 08 38 83', TRUE, '2025-05-05 09:55:00', '2025-05-05 09:55:00'),
        (101, 'Meryem', 'Alaoui', 'meryem.alaoui@exemple.ma', '$2a$10$wuzwabdvCDfzQvr5rkTTTOCrBV1nMjw6U2XN587Mywdt4aL4vno0i', '07 68 95 04 86', TRUE, '2025-05-05 15:20:00', '2025-05-05 15:20:00'),
        (102, 'Salma', 'Idrissi', 'salma.idrissi@exemple.ma', '$2a$10$o/EJP24mzJ2QiVy7d2Gh8OuDEwRCsVJaIENIHd/mv1.syymM8N0cK', '07 43 13 97 61', TRUE, '2025-05-07 10:17:00', '2025-05-07 10:17:00'),
        (103, 'Oumaima', 'Ouazzani', 'oumaima.ouazzani@exemple.ma', '$2a$10$2M2bhkVO5MIJ1i0vbK.pE.pEjLYHvycdtuLGBzSam49OSImItYlb6', '07 79 74 09 74', TRUE, '2025-05-10 10:13:00', '2025-05-10 10:13:00'),
        (104, 'Saad', 'Tazi', 'saad.tazi@exemple.ma', '$2a$10$y5p4ITTc439ed5qjTT2yhu6hCkS0iBCwnIOx18Dsxc97m3/rcW.Om', '07 56 41 02 90', TRUE, '2025-05-10 14:55:00', '2025-05-10 14:55:00'),
        (105, 'Amine', 'Amrani', 'amine.amrani@exemple.ma', '$2a$10$MQdfyxIP5cqo1GI9w8NwfOL0dKbzHdVixJatXJV6UHSEdjMiTb52u', '07 72 90 35 86', TRUE, '2025-05-11 15:30:00', '2025-05-11 15:30:00'),
        (106, 'Othmane', 'Saidi', 'othmane.saidi@exemple.ma', '$2a$10$7870vwFdolTBkcl9Vjvq8eU6uvOQ9GOURdHcTCjLl7PMDMacDSoLK', '07 61 08 08 33', TRUE, '2025-05-11 17:29:00', '2025-05-11 17:29:00'),
        (107, 'Saad', 'Benjelloun', 'saad.benjelloun@exemple.ma', '$2a$10$hFsrlq3S4KcgVpDFSfwwr.RXVFHp25dyRcSddJNl7UoTweArLPw7a', '07 30 63 99 53', TRUE, '2025-05-15 11:42:00', '2025-05-15 11:42:00'),
        (108, 'Adam', 'Benjelloun', 'adam.benjelloun@exemple.ma', '$2a$10$Gwq98xlgQX7jeQS8JTYwJelyI8AsZ0lOOYOnM2onlMDGsLHxa3PCS', '06 13 81 42 08', TRUE, '2025-05-17 16:54:00', '2025-05-17 16:54:00'),
        (109, 'Zakaria', 'Berrada', 'zakaria.berrada@exemple.ma', '$2a$10$pab1j.K6ekuxjt3E3ltuL.B83FxHE6y4UhB6HpkgUqmB8zdTaofTq', '07 75 54 06 75', TRUE, '2025-05-20 17:33:00', '2025-05-20 17:33:00'),
        (110, 'Nour', 'Chraibi', 'nour.chraibi@exemple.ma', '$2a$10$6wqORTrhGIMHZ2oU0Tpva.DIbvDvOdRocbdUiIK7f9epqZugwKZlK', '07 80 40 31 48', TRUE, '2025-05-21 21:14:00', '2025-05-21 21:14:00'),
        (111, 'Zineb', 'Tahiri', 'zineb.tahiri@exemple.ma', '$2a$10$w0XZ7TNeNP9G4RIBVRSjt.NIBOefqOk7PdomaxOQwbUjPBwuW.sRO', '06 53 52 94 32', TRUE, '2025-05-21 21:18:00', '2025-05-21 21:18:00'),
        (112, 'Anas', 'El Khatib', 'anas.elkhatib2@exemple.ma', '$2a$10$3ctts3ctnPchMLGKUjxXquFAkiYVw/1I9JZfiAc2dc4L7BUY6J1Hy', '06 67 33 77 68', TRUE, '2025-05-26 10:45:00', '2025-05-26 10:45:00'),
        (113, 'Zakaria', 'Belkadi', 'zakaria.belkadi@exemple.ma', '$2a$10$jNeN1mr5JFafrf.R./NY3.pDvsA17uE.8h5LdL6Tw3Xqdn5S0b4Z2', '07 15 58 19 26', TRUE, '2025-06-01 16:56:00', '2025-06-01 16:56:00'),
        (114, 'Sara', 'Tazi', 'sara.tazi@exemple.ma', '$2a$10$txCEHm/m37nzeO7Nur.L3OFUOY2IWL8Qw6GxEIyNUQHqLfF7Dm4mO', '06 60 80 45 98', TRUE, '2025-06-01 17:36:00', '2025-06-01 17:36:00'),
        (115, 'Kenza', 'Zouhair', 'kenza.zouhair@exemple.ma', '$2a$10$WT9QPs/0h64nY2FV8tJ0s.arvX7Sk8hhfEkxZYTopnkPak27l6O6W', '07 94 95 79 85', TRUE, '2025-06-03 09:05:00', '2025-06-03 09:05:00'),
        (116, 'Meryem', 'Tahiri', 'meryem.tahiri@exemple.ma', '$2a$10$bkxspia6invVigT3MOfgoe/vROhl8cL/1spKrROxWyjMA71EOH57u', '07 84 22 60 12', TRUE, '2025-06-04 10:31:00', '2025-06-04 10:31:00'),
        (117, 'Mohamed', 'Hajji', 'mohamed.hajji2@exemple.ma', '$2a$10$rAsiG6VIVSslCnZrjJf.9O5fx7vcypUGqCBi60Su/whfvjOsCbfKe', '07 89 39 04 80', TRUE, '2025-06-08 21:28:00', '2025-06-08 21:28:00'),
        (118, 'Oumaima', 'Benali', 'oumaima.benali@exemple.ma', '$2a$10$dz2Y/5F1Sje6t4gxchMk/uqYA84IttLD6prpKD0VC5OgwycL8Dsb6', '07 38 97 21 14', TRUE, '2025-06-10 13:51:00', '2025-06-10 13:51:00'),
        (119, 'Mohamed', 'Chraibi', 'mohamed.chraibi@exemple.ma', '$2a$10$zrwwM7LBWDvnMpYga52I4.X9CkZ8WpazRE/s.sQHvHRBGQOwqF3Ge', '06 35 50 18 20', TRUE, '2025-06-18 19:08:00', '2025-06-18 19:08:00'),
        (120, 'Zakaria', 'Bouzidi', 'zakaria.bouzidi@exemple.ma', '$2a$10$v3R1/WrVaaTLBLTz0e5UVeyBmSPs7cC9yNAh8/gdsHCH0mrNXiGDe', '06 44 55 97 40', TRUE, '2025-06-22 10:21:00', '2025-06-22 10:21:00'),
        (121, 'Rim', 'Sqalli', 'rim.sqalli@exemple.ma', '$2a$10$nwQz.EzpcLQy5kmbdtrpROhkh9eEG5ipfq1Gakb/cAuZFWr/VRy8K', '06 90 95 87 71', TRUE, '2025-06-22 14:01:00', '2025-06-22 14:01:00'),
        (122, 'Hiba', 'El Ouardi', 'hiba.elouardi@exemple.ma', '$2a$10$fekizZp9yKUkJ6QhkG7Nue/zoI/LLbjPNJH7RK03flHcfZ.ueGjWi', '07 70 94 04 83', TRUE, '2025-06-24 10:43:00', '2025-06-24 10:43:00'),
        (123, 'Anas', 'Ouazzani', 'anas.ouazzani@exemple.ma', '$2a$10$5UIPy6UdfqhRc0TLzmnZ0e.mI2eaDKRf/Vf5OLO4PuwI7OYQQkBVK', '06 47 10 44 62', TRUE, '2025-06-27 17:14:00', '2025-06-27 17:14:00'),
        (124, 'Othmane', 'Idrissi', 'othmane.idrissi@exemple.ma', '$2a$10$Tvq1QD3sDD6h6BoJkfNcw.3eglA4zgWM8p0VI2OAWBhvZpzbORU/G', '06 95 67 04 29', TRUE, '2025-06-30 18:42:00', '2025-06-30 18:42:00'),
        (125, 'Asmae', 'Chraibi', 'asmae.chraibi@exemple.ma', '$2a$10$vaiJyMEwiNCEdMsQl78E4.wWWAQgU5btnBvzi72r..IKGYP7Augau', '07 66 79 79 25', TRUE, '2025-07-01 10:06:00', '2025-07-01 10:06:00'),
        (126, 'Nabil', 'Belkadi', 'nabil.belkadi3@exemple.ma', '$2a$10$bmlfIFk9GaBUHq4cM9ajkOPz6DOxdtUJrYx/wO6mjekACC8KTtQhm', '06 97 63 20 39', TRUE, '2025-07-02 10:27:00', '2025-07-02 10:27:00'),
        (127, 'Zineb', 'Benjelloun', 'zineb.benjelloun@exemple.ma', '$2a$10$Sgkf7S2/xVqAapKidGPtKOraUSx6gk.mmS1M1x0LxaUdbruNXtQkq', '07 67 57 97 25', TRUE, '2025-07-02 13:28:00', '2025-07-02 13:28:00'),
        (128, 'Anas', 'Amrani', 'anas.amrani@exemple.ma', '$2a$10$9e4u5VXq/Lq008lTZBLpluHX8ZSXEB7P19MHo3N/u7JapB5oxSJ8m', '06 14 85 75 11', TRUE, '2025-07-02 15:04:00', '2025-07-02 15:04:00'),
        (129, 'Sara', 'Benali', 'sara.benali@exemple.ma', '$2a$10$58rYqk7KrggOAJpnAyxfSe4uhMDnuV8tgMxVe/Yw/qCuenE7Z0QKe', '07 98 93 17 31', TRUE, '2025-07-05 11:11:00', '2025-07-05 11:11:00'),
        (130, 'Amine', 'Cherkaoui', 'amine.cherkaoui@exemple.ma', '$2a$10$6iVn/4QJ3OmlYcqFVaA4zebiQ0ciH8LA1jCkGMAMJXxcacsdas6Ve', '06 51 18 83 51', TRUE, '2025-07-05 11:16:00', '2025-07-05 11:16:00'),
        (131, 'Fatima Zahra', 'Bennani', 'fatimazahra.bennani@exemple.ma', '$2a$10$DBEJID0RfFiCgZAAERO9vOKj09wX0WItZ7I9cNPgEfK1iklu6lNhu', '06 99 92 87 34', TRUE, '2025-07-05 17:17:00', '2025-07-05 17:17:00'),
        (132, 'Oumaima', 'Sqalli', 'oumaima.sqalli@exemple.ma', '$2a$10$hB2NV4/IFNEyrnpD06VizOVMLGjnnyBAunrDtKXo6j8wqisUP/87K', '07 93 55 48 58', TRUE, '2025-07-12 16:31:00', '2025-07-12 16:31:00'),
        (133, 'Nadia', 'El Amrani', 'nadia.elamrani@exemple.ma', '$2a$10$FoYDCEYW/h9rWRSKmHgrHe0AQjsbKdJHEAYj6NJBQVbSBlv3z5YRi', '07 92 32 15 66', TRUE, '2025-07-12 20:55:00', '2025-07-12 20:55:00'),
        (134, 'Mehdi', 'Idrissi', 'mehdi.idrissi@exemple.ma', '$2a$10$HqcfDeMVZsJvyQe5nm94IOQ/idXp42DE8hkKDMFPpuJJQfvCI3yVO', '07 58 74 10 29', TRUE, '2025-07-15 12:33:00', '2025-07-15 12:33:00'),
        (135, 'Asmae', 'Cherkaoui', 'asmae.cherkaoui@exemple.ma', '$2a$10$0YXSdDPSsbD0U5O8HlkreOpdbp/sZiOC0W6ALP4bhk6bNm1.EMY8q', '06 22 81 87 27', TRUE, '2025-07-19 19:25:00', '2025-07-19 19:25:00'),
        (136, 'Fatima Zahra', 'Idrissi', 'fatimazahra.idrissi@exemple.ma', '$2a$10$WCKeUItYuN4wSGt/ImS1Je1AZ6EWt0.zFYacaPFhLMI5Dr6JlVQS2', '06 40 63 59 74', TRUE, '2025-07-20 12:58:00', '2025-07-20 12:58:00'),
        (137, 'Chaimae', 'Belkadi', 'chaimae.belkadi@exemple.ma', '$2a$10$nj0n.TvKOLz5HMmPUzNoauM/McjXUdBj1PzNwtQ.bKa/fm7BJJBtG', '07 76 41 34 90', TRUE, '2025-07-22 09:48:00', '2025-07-22 09:48:00'),
        (138, 'Nabil', 'Sqalli', 'nabil.sqalli2@exemple.ma', '$2a$10$CpLbSwOacOqEAPagJRnKw.5DX56wVrec8LxCC9US9H1TIv88w..Ni', '06 12 66 87 72', TRUE, '2025-07-24 08:16:00', '2025-07-24 08:16:00'),
        (139, 'Salma', 'Zouhair', 'salma.zouhair@exemple.ma', '$2a$10$FjddkxRowjzItN106NagD.9BnqFEl1eInpiewOkktVvsE/y7sMsaG', '07 26 33 10 91', TRUE, '2025-07-25 09:37:00', '2025-07-25 09:37:00'),
        (140, 'Khadija', 'Moussaoui', 'khadija.moussaoui2@exemple.ma', '$2a$10$1RIOCrzS3KcoRjn5ZBz9TOg9z5hpmoZMTsns1Lo8XDH1VjVr40ldC', '07 42 00 45 85', TRUE, '2025-07-27 09:08:00', '2025-07-27 09:08:00'),
        (141, 'Kenza', 'Idrissi', 'kenza.idrissi@exemple.ma', '$2a$10$KJxg2nqyZ3IOv8X1/e7zF.jEPmag0Cpthf3DkPQvgyWUZp6hUcdye', '07 15 76 01 07', TRUE, '2025-07-27 15:06:00', '2025-07-27 15:06:00'),
        (142, 'Rim', 'Belkadi', 'rim.belkadi@exemple.ma', '$2a$10$2MFEwuli7ZcoEsU7jAbFhuw/VUIHEEzHwxlD4Tzchco23J647VUCa', '06 65 82 33 56', TRUE, '2025-07-27 20:12:00', '2025-07-27 20:12:00'),
        (143, 'Salma', 'Benjelloun', 'salma.benjelloun2@exemple.ma', '$2a$10$QkPoEtcUj/qUCTd4uVsnr.k2sUiAitwDU0PbchvfjZ/7eFQ7rjwL6', '07 10 88 31 81', TRUE, '2025-07-28 15:45:00', '2025-07-28 15:45:00'),
        (144, 'Kenza', 'Naciri', 'kenza.naciri@exemple.ma', '$2a$10$Xj6EaBfjZXt60i3Op1gJxO27ypyJ./8erLpU1HfddlkIQplbOQTc.', '07 10 46 16 07', TRUE, '2025-08-04 11:34:00', '2025-08-04 11:34:00'),
        (145, 'Rim', 'Idrissi', 'rim.idrissi@exemple.ma', '$2a$10$10m1zE/kzTswM7GVOG6chutUeNzT9Ey1.EWK/4KStzY1AVTodVwnW', '06 30 09 99 06', TRUE, '2025-08-06 15:40:00', '2025-08-06 15:40:00'),
        (146, 'Nadia', 'El Ouardi', 'nadia.elouardi@exemple.ma', '$2a$10$Wyy1u0E/9WP6IO4ewmEqE.hNRM/m3H01Q.xOoHxgfTt3LSQplu5QG', '07 25 62 93 78', TRUE, '2025-08-09 09:42:00', '2025-08-09 09:42:00'),
        (147, 'Anas', 'Zouhair', 'anas.zouhair@exemple.ma', '$2a$10$7hNUc56X0TrmlZ1Jyagk.eCCcrGako/PI22WNTBaV0SEd0vPd46VK', '06 11 85 10 82', TRUE, '2025-08-09 18:45:00', '2025-08-09 18:45:00'),
        (148, 'Imane', 'Kettani', 'imane.kettani@exemple.ma', '$2a$10$vYCjNOfvQEqVcNugvSuV7emiAUVNs.05sX2UQZE3oSaNkL8k6P6jS', '07 41 39 84 30', TRUE, '2025-08-12 21:26:00', '2025-08-12 21:26:00'),
        (149, 'Hiba', 'Alaoui', 'hiba.alaoui@exemple.ma', '$2a$10$Mbju.4EyCMYqlJTkG52eROZLhjYHDrrPG7RY9pV8u/9bEurjLMNlS', '07 15 03 43 02', TRUE, '2025-08-13 12:12:00', '2025-08-13 12:12:00'),
        (150, 'Amine', 'Sqalli', 'amine.sqalli@exemple.ma', '$2a$10$ntpTR4dFS8hYysh6marAnufD/cQGNqh2mLIB7GzFL0ZQhPboEcjqO', '06 86 12 37 53', TRUE, '2025-08-14 12:05:00', '2025-08-14 12:05:00'),
        (151, 'Oumaima', 'Bouzidi', 'oumaima.bouzidi@exemple.ma', '$2a$10$I3ydKiLvfiggiSuG3sToGOSsnUX4t0hU32SDnYYBo4vrOleMhRURe', '06 14 54 87 34', TRUE, '2025-08-15 10:46:00', '2025-08-15 10:46:00'),
        (152, 'Nabil', 'Sqalli', 'nabil.sqalli@exemple.ma', '$2a$10$su7Kk7CQIyYU9WmaluUnIOADK0A1TvRRVoLnW68Npsi9dpEFma9ZG', '06 52 95 43 11', TRUE, '2025-08-16 12:55:00', '2025-08-16 12:55:00'),
        (153, 'Ilyas', 'Naciri', 'ilyas.naciri@exemple.ma', '$2a$10$FUXSMc4jxQ34ZcXN1REnhuRtvLnml.Rn/KAE6hHNlBj61J3zaZLhm', '06 83 92 02 58', TRUE, '2025-08-25 15:50:00', '2025-08-25 15:50:00'),
        (154, 'Reda', 'Sqalli', 'reda.sqalli@exemple.ma', '$2a$10$wqGCPpjmE3BOBY0dlNRwBuviLec3OCGAV8bvb6u4GfLRtOQqTySGS', '07 67 29 23 37', TRUE, '2025-08-28 18:47:00', '2025-08-28 18:47:00'),
        (155, 'Youssef', 'Ouazzani', 'youssef.ouazzani@exemple.ma', '$2a$10$lzXGXnlV992TtJm6.74CSugucX5VC7O5UWdBj..J.6E1Gw4JliMyi', '06 62 18 15 45', TRUE, '2025-08-29 13:31:00', '2025-08-29 13:31:00'),
        (156, 'Chaimae', 'Berrada', 'chaimae.berrada@exemple.ma', '$2a$10$wfCqiAsSjTGdfNmK6rS2WeS6VYXV3M9NsGhc.NwKWzPStXJomXgou', '07 53 84 83 71', TRUE, '2025-09-02 09:41:00', '2025-09-02 09:41:00'),
        (157, 'Soufiane', 'Belkadi', 'soufiane.belkadi2@exemple.ma', '$2a$10$wsKkONlOmSWv7RtNyXWluuvUE.UfUkrLeWUJ3QjBr8lDeNSl2p1tO', '07 35 79 57 22', TRUE, '2025-09-03 08:44:00', '2025-09-03 08:44:00'),
        (158, 'Yasmine', 'Rami', 'yasmine.rami@exemple.ma', '$2a$10$eC8toXLiZgcsY7gV8qm5..pTjmaTVZzMK3blzI0Ra1zee71DoR0xa', '07 46 74 74 51', TRUE, '2025-09-13 11:20:00', '2025-09-13 11:20:00'),
        (159, 'Omar', 'El Mansouri', 'omar.elmansouri2@exemple.ma', '$2a$10$R6ELZEtTLZmgLWkFnPVocOUy9PK270tbST6DfWDWrCKAhXm9u00yK', '06 30 47 65 46', TRUE, '2025-09-16 13:40:00', '2025-09-16 13:40:00'),
        (160, 'Mehdi', 'Zouhair', 'mehdi.zouhair@exemple.ma', '$2a$10$jNdS4X00.b.pVz3MTnjePODhn05IPKigQmJQ4qyiaffOOZBA3knMG', '07 57 53 76 39', TRUE, '2025-09-20 16:59:00', '2025-09-20 16:59:00'),
        (161, 'Hicham', 'Bouzidi', 'hicham.bouzidi@exemple.ma', '$2a$10$1g6wIX5Xi3dSH6WzYWR8eOlI2XKuXoRxNgnbKWJYiQSw1gGR4/zsW', '07 52 47 87 30', TRUE, '2025-09-30 17:27:00', '2025-09-30 17:27:00'),
        (162, 'Soufiane', 'Saidi', 'soufiane.saidi@exemple.ma', '$2a$10$TRX5wP6.Rfw19E4BN5AJzOc5Zevt2DssD736iscxxiO3B5Hj9UIOa', '06 13 48 34 87', TRUE, '2025-10-06 09:28:00', '2025-10-06 09:28:00'),
        (163, 'Mohamed', 'Lahlou', 'mohamed.lahlou@exemple.ma', '$2a$10$gSRgv8iHRLjnl6cHkVCsQugN4jsC5jCgGnAT2pCniGJIFHiZdn10K', '06 62 17 03 03', TRUE, '2025-10-15 15:31:00', '2025-10-15 15:31:00'),
        (164, 'Imane', 'El Amrani', 'imane.elamrani@exemple.ma', '$2a$10$JbBib0UAQtETbHVIEd.xiuj5z2ETvhZevkv/pu9TC2iKLmr9dWL8W', '07 70 41 68 19', TRUE, '2025-10-16 15:19:00', '2025-10-16 15:19:00'),
        (165, 'Nour', 'Benjelloun', 'nour.benjelloun@exemple.ma', '$2a$10$AIusj2mkD.CW8seHXiXEYORmIoAI1PW3bQpHkOElPjvVtabQx0PiO', '06 50 99 16 38', TRUE, '2025-10-17 11:58:00', '2025-10-17 11:58:00'),
        (166, 'Ghita', 'Amrani', 'ghita.amrani@exemple.ma', '$2a$10$VUs4WGo5/JyIL/pZCzIAde0Df9QsNU4Mr5iLjo4ZusawWVvrOUZ7u', '07 96 29 33 14', TRUE, '2025-10-17 19:41:00', '2025-10-17 19:41:00'),
        (167, 'Imane', 'Sqalli', 'imane.sqalli@exemple.ma', '$2a$10$3.Yz7wj/qIOVDQiCCQilnO49WnU9Vz0h4LOp2O17Gr.0rek1zl/x2', '07 33 79 41 43', TRUE, '2025-10-20 09:56:00', '2025-10-20 09:56:00'),
        (168, 'Othmane', 'Moussaoui', 'othmane.moussaoui@exemple.ma', '$2a$10$Q9euIxB0V7r/XJ3mbr/fruChHukt6CMnu.RSstFWDoS4W69KYe2HS', '07 20 60 15 84', TRUE, '2025-10-20 12:12:00', '2025-10-20 12:12:00'),
        (169, 'Amine', 'Bouzidi', 'amine.bouzidi@exemple.ma', '$2a$10$6RHlmaoxVm3U8FucF0P.jeGj6tjTlVh7k2yvf6hWPpzBnu7sCEdTa', '06 88 88 87 50', TRUE, '2025-10-23 11:33:00', '2025-10-23 11:33:00'),
        (170, 'Zakaria', 'Filali', 'zakaria.filali@exemple.ma', '$2a$10$AnvzTxwVUQzpJM0v6rgM8e2ZsbIEfOsHleugNgoopQXOsalxqEhtO', '07 43 82 99 98', TRUE, '2025-10-30 12:31:00', '2025-10-30 12:31:00'),
        (171, 'Meryem', 'Moussaoui', 'meryem.moussaoui@exemple.ma', '$2a$10$KB/Y8wXyaiVzss.bQpyPr.QLB09eAkY/OrkGzF1YB082HecaQ7jTO', '07 60 83 98 39', TRUE, '2025-11-04 09:58:00', '2025-11-04 09:58:00'),
        (172, 'Ilyas', 'Ouazzani', 'ilyas.ouazzani@exemple.ma', '$2a$10$TR0076ZvOoIB.VY1RKcUbuDZc2BLeEk6NEYalDjrqzHBLmdz4gUs.', '06 32 82 12 14', TRUE, '2025-11-05 16:55:00', '2025-11-05 16:55:00'),
        (173, 'Salma', 'Saidi', 'salma.saidi@exemple.ma', '$2a$10$5lOAVHem1kCmPv8AGqVh7OnNUeoMR5eMLKTbs/GbI5weaD.f9b2ba', '06 66 48 94 37', TRUE, '2025-11-08 11:01:00', '2025-11-08 11:01:00'),
        (174, 'Amine', 'Saidi', 'amine.saidi@exemple.ma', '$2a$10$LmvzBByB3lJnSdNR6kCc1Oenw9UFhz4Zt9kz9hvf7ukfVuuh.uSWi', '06 82 70 18 40', TRUE, '2025-11-08 11:21:00', '2025-11-08 11:21:00'),
        (175, 'Salma', 'Alaoui', 'salma.alaoui@exemple.ma', '$2a$10$JFOLtPOnUhmB1F5s.IuPSuhlegNBNFzo.Krp6JFjZzG8UORRs7F96', '06 48 80 06 02', TRUE, '2025-11-08 15:47:00', '2025-11-08 15:47:00'),
        (176, 'Othmane', 'Fassi', 'othmane.fassi@exemple.ma', '$2a$10$Dx/5DnDdW8MHMl4PTXgaDumCHnUnCjkVXIjWXTAKy//BqqbwIBXna', '06 15 73 54 40', TRUE, '2025-11-09 19:44:00', '2025-11-09 19:44:00'),
        (177, 'Hicham', 'Hajji', 'hicham.hajji@exemple.ma', '$2a$10$2JdjP2g1z7HMxgFpnb6DBOpGrwjq6ryE8poheymEQxRQLLXzI0vwK', '06 39 17 18 65', TRUE, '2025-11-12 09:01:00', '2025-11-12 09:01:00'),
        (178, 'Khalid', 'Rami', 'khalid.rami@exemple.ma', '$2a$10$SJvRJ9rE8dJMP//Bn.WCUeT2W4PiA7l8tDHNKs1qvpFWcJvY4Tqeq', '06 45 96 85 75', TRUE, '2025-11-16 09:09:00', '2025-11-16 09:09:00'),
        (179, 'Reda', 'Haddad', 'reda.haddad@exemple.ma', '$2a$10$QccsfGg.jFRg3661.JysEuq1ydDWpkuZIIZwHMiAiVj6DATjM29e.', '06 27 61 69 73', TRUE, '2025-11-17 19:08:00', '2025-11-17 19:08:00'),
        (180, 'Laila', 'Saidi', 'laila.saidi@exemple.ma', '$2a$10$KbIJ95H7MiaxnBBm1T.4vuTdYXjhLEOJ17Ol5aq1vqeaP3LAiBIcK', '06 87 24 44 82', TRUE, '2025-11-27 15:43:00', '2025-11-27 15:43:00'),
        (181, 'Omar', 'Filali', 'omar.filali@exemple.ma', '$2a$10$ux5t4jqQ4K.jIJrwzWt2IuecZBXn2N././4Uvcvud/umYNa/T7uIO', '07 48 84 88 55', TRUE, '2025-11-28 19:41:00', '2025-11-28 19:41:00'),
        (182, 'Oumaima', 'Saidi', 'oumaima.saidi@exemple.ma', '$2a$10$aCqZ2LRXH567W4y4dWQhl.rwK4k6t1pet6HdpnuWSk.40DJfGBo.2', '06 83 40 10 27', TRUE, '2025-12-04 18:27:00', '2025-12-04 18:27:00'),
        (183, 'Nour', 'Sqalli', 'nour.sqalli@exemple.ma', '$2a$10$hPgGdLKMgnXVDVMpxBVSg.YGRE6JeiJNFKvaxSNWo5Ikds7a.NWMW', '07 11 44 22 47', TRUE, '2025-12-05 14:45:00', '2025-12-05 14:45:00'),
        (184, 'Oumaima', 'Fassi', 'oumaima.fassi@exemple.ma', '$2a$10$AO4OvkOKyHfzuZKmf2gKreMbm6d6QT/HFINmeZLMi/GAbWsltkJjm', '07 28 10 12 18', TRUE, '2025-12-05 20:25:00', '2025-12-05 20:25:00'),
        (185, 'Oumaima', 'Idrissi', 'oumaima.idrissi@exemple.ma', '$2a$10$pqdZ8FOCGp.V3a/cP9TTT./fmKhlAYco7r.Tx9VbFwuSyTJWNn14u', '06 34 22 28 00', TRUE, '2025-12-06 09:28:00', '2025-12-06 09:28:00'),
        (186, 'Houda', 'Moussaoui', 'houda.moussaoui@exemple.ma', '$2a$10$aweamuHsS9LkSPJYx.DQoOExAECUr0UG8.mdZyNseC1GlPTMwwXcu', '07 58 08 50 87', TRUE, '2025-12-13 13:05:00', '2025-12-13 13:05:00'),
        (187, 'Rayane', 'El Khatib', 'rayane.elkhatib@exemple.ma', '$2a$10$GAY4r1QMWbkSaao/4bi6j.nmNfDGvVKGM1yxp02uxiduqydl7H2ye', '06 37 35 10 35', TRUE, '2025-12-13 19:13:00', '2025-12-13 19:13:00'),
        (188, 'Laila', 'El Ouardi', 'laila.elouardi@exemple.ma', '$2a$10$dth66eQnSU54Ahg4NeQ7QeEMQkHGUT7cLC1B0Zi9ZMitBsewPCyLS', '06 53 58 86 65', TRUE, '2025-12-15 09:20:00', '2025-12-15 09:20:00'),
        (189, 'Asmae', 'Berrada', 'asmae.berrada@exemple.ma', '$2a$10$P2pz6vTq.yoGrBIaYyjazutKW9RN0HO7HvxoRT4U6Roil004zm2u.', '07 14 93 83 59', TRUE, '2025-12-17 21:08:00', '2025-12-17 21:08:00'),
        (190, 'Khadija', 'El Khatib', 'khadija.elkhatib@exemple.ma', '$2a$10$bKyPLWjiENL5Y.G/8FnanubaOKaeLLOaM03oPvdtux2hrbO4XbDea', '07 93 66 36 89', TRUE, '2025-12-18 16:55:00', '2025-12-18 16:55:00'),
        (191, 'Mehdi', 'El Mansouri', 'mehdi.elmansouri@exemple.ma', '$2a$10$21l//Nk/BT47QzUVWHcEzekXWWTl0i22iFT6joA8Y74x.k4mC3uQS', '06 14 99 12 17', TRUE, '2025-12-24 08:47:00', '2025-12-24 08:47:00'),
        (192, 'Adam', 'El Ouardi', 'adam.elouardi@exemple.ma', '$2a$10$9BoOWe8yj9SqS8zbCUUm5eoyOHxYTLiu45rJaucDZxCNRP/jdA.L2', '06 19 19 53 81', TRUE, '2025-12-30 14:32:00', '2025-12-30 14:32:00'),
        (193, 'Rim', 'El Mansouri', 'rim.elmansouri@exemple.ma', '$2a$10$Evaql7/4dcMeHk9QP.2DdOH/rDD9TyATkpLyxhG73h4KhWQEy1akK', '06 36 23 23 79', TRUE, '2025-12-30 15:00:00', '2025-12-30 15:00:00'),
        (194, 'Khalid', 'Bouzidi', 'khalid.bouzidi2@exemple.ma', '$2a$10$TR/oba.C3HFgcFGleoxlc.4e7SpNBJLuP/.y1mEk2TsAbtNQb44W.', '07 48 94 15 52', TRUE, '2026-01-01 12:43:00', '2026-01-01 12:43:00'),
        (195, 'Omar', 'Lahlou', 'omar.lahlou@exemple.ma', '$2a$10$NpnNvwHGFLrItM9iNTKJzO6J8juzc4aafl8UsQF.awdcuLKdqI7vy', '07 14 38 80 83', TRUE, '2026-01-03 20:41:00', '2026-01-03 20:41:00'),
        (196, 'Aya', 'El Khatib', 'aya.elkhatib@exemple.ma', '$2a$10$P7FhU2VlBefO.DfJI6gym.m1nwmFtREX8EXRrDChT6PHrMxcbnN1e', '06 56 68 08 00', TRUE, '2026-01-07 12:52:00', '2026-01-07 12:52:00'),
        (197, 'Imane', 'Benjelloun', 'imane.benjelloun2@exemple.ma', '$2a$10$nOkB07OWTN4aSDxU/4SDxuWqcBajw0cmkJ.YmN2pstf6mrgXXhTWe', '06 19 27 19 56', TRUE, '2026-01-08 18:02:00', '2026-01-08 18:02:00'),
        (198, 'Meryem', 'Benjelloun', 'meryem.benjelloun@exemple.ma', '$2a$10$oYsi96v3eSH7wrx3rgU68ucc16MQAJ/dgd9ro84QaKT60RKV6SodK', '06 84 54 45 54', TRUE, '2026-01-12 12:29:00', '2026-01-12 12:29:00'),
        (199, 'Nadia', 'El Mansouri', 'nadia.elmansouri@exemple.ma', '$2a$10$rtNpnwV1awxlI1lo4oVNRuuPAQJS.G33y1JS4wLIpRQeNExbmT/5K', '07 37 09 21 64', TRUE, '2026-01-14 18:28:00', '2026-01-14 18:28:00'),
        (200, 'Khadija', 'Tazi', 'khadija.tazi@exemple.ma', '$2a$10$dqa//W25/Fy3Sa5tlWmRZebFYB2v8wID7VPW05kCiH7yf9BNXYDje', '07 78 76 12 42', TRUE, '2026-01-17 14:24:00', '2026-01-17 14:24:00'),
        (201, 'Zineb', 'Ouazzani', 'zineb.ouazzani@exemple.ma', '$2a$10$MRB8WQeItB.j0.TQ6CFPu.qYwz/yi0nDsItS/WYh2BcHG16TZ2LRW', '06 28 64 29 37', TRUE, '2026-01-20 12:04:00', '2026-01-20 12:04:00'),
        (202, 'Meryem', 'Bouzidi', 'meryem.bouzidi@exemple.ma', '$2a$10$bvaey4WN4pOGXU9N16LYQO.YoOvyKRcIlve.CWIcWC0.BtDVC6Rk2', '06 61 28 50 62', TRUE, '2026-01-20 19:23:00', '2026-01-20 19:23:00'),
        (203, 'Laila', 'Saidi', 'laila.saidi2@exemple.ma', '$2a$10$HMfp46v4apJ44M0bdgHj0.V80htFtnrDFs09FAydvZBsV/fT8qmau', '06 90 08 29 30', TRUE, '2026-01-21 11:47:00', '2026-01-21 11:47:00'),
        (204, 'Karim', 'Idrissi', 'karim.idrissi@exemple.ma', '$2a$10$2W1I0QxZwfpttqSIa8Vxie8cJ8e5VvDIpwTsYMdcsQP5LTvHJj4Qq', '06 92 11 92 12', TRUE, '2026-01-22 15:43:00', '2026-01-22 15:43:00'),
        (205, 'Omar', 'Haddad', 'omar.haddad@exemple.ma', '$2a$10$h/DdvrsaGl6iYNbeMLYej.fPk/wO/57YtpcE/OhocKi/sgvZRZoQC', '06 68 16 79 33', TRUE, '2026-01-22 18:43:00', '2026-01-22 18:43:00'),
        (206, 'Imane', 'Benjelloun', 'imane.benjelloun@exemple.ma', '$2a$10$t.T3LCm9GpxUzHIxz8RS3OC/9lp.BAlvRh9YjrMEurMj9TOvkp2yu', '07 14 09 38 85', TRUE, '2026-01-26 14:04:00', '2026-01-26 14:04:00'),
        (207, 'Meryem', 'El Mansouri', 'meryem.elmansouri@exemple.ma', '$2a$10$1rnXAH/yCGSikXSh282u7OurcOcYP.zzAQ2e4xwj2md.87Qzxt/q2', '06 50 35 23 15', TRUE, '2026-01-26 17:18:00', '2026-01-26 17:18:00'),
        (208, 'Nabil', 'Belkadi', 'nabil.belkadi2@exemple.ma', '$2a$10$qxP34sWjbvWJHvAyiUIs/u.6NmpFy4NQiFfMMkL46m3AT1T02uBGa', '07 30 77 66 62', TRUE, '2026-01-27 12:08:00', '2026-01-27 12:08:00'),
        (209, 'Kenza', 'Sqalli', 'kenza.sqalli@exemple.ma', '$2a$10$lV6MYJPyPhQ87hBPQ3J7NeMQkiB1pg.wHmYoXyHtPez8MUkss7u8W', '06 82 15 61 42', TRUE, '2026-01-28 14:35:00', '2026-01-28 14:35:00'),
        (210, 'Ilyas', 'Idrissi', 'ilyas.idrissi@exemple.ma', '$2a$10$m76e1vhJpEpZRScTYAwRLebR6Xq6QFYT7DeLvsjnZBU6Dpy05ujMW', '06 92 73 43 55', TRUE, '2026-01-28 16:05:00', '2026-01-28 16:05:00'),
        (211, 'Youssef', 'Kettani', 'youssef.kettani@exemple.ma', '$2a$10$zspnpsjQDKAuwyWXGGHkaODB5W4xHin4pBjC7Z2gk9oPO90exS4Pq', '06 96 77 79 51', TRUE, '2026-01-29 17:28:00', '2026-01-29 17:28:00'),
        (212, 'Yasmine', 'Alaoui', 'yasmine.alaoui2@exemple.ma', '$2a$10$Fywm6DuCd5kG6eSXL8Jca.aV71uAxjKn6iUwDlV1D01lLzbFPsn3e', '07 14 12 75 92', TRUE, '2026-02-06 10:32:00', '2026-02-06 10:32:00'),
        (213, 'Zakaria', 'Hajji', 'zakaria.hajji@exemple.ma', '$2a$10$S2lTryvir2dsKNsg0PRsOuQg28orUDWOqidyb1i3UgHDzF1Xv1/Au', '06 73 15 54 89', TRUE, '2026-02-08 21:32:00', '2026-02-08 21:32:00'),
        (214, 'Hiba', 'Naciri', 'hiba.naciri@exemple.ma', '$2a$10$cuFSThAuCGbgc8cjFaATYO5LGyHXuk9G0ybV80TYKhkheWsCU0eJy', '07 92 17 73 61', TRUE, '2026-02-10 13:04:00', '2026-02-10 13:04:00'),
        (215, 'Ghita', 'Naciri', 'ghita.naciri@exemple.ma', '$2a$10$YeJr7FtsFsDsCo4Nzj0gdOObtZyi3PHzqmhMB1mWTtvMbwIXupgXK', '07 86 99 61 98', TRUE, '2026-02-14 18:24:00', '2026-02-14 18:24:00'),
        (216, 'Ayoub', 'El Mansouri', 'ayoub.elmansouri@exemple.ma', '$2a$10$fLPkIbclZ4RedhKyCtJE0eB0WIuG60I2ieuZ0ptXuZz1ZL3a80Qhm', '06 22 01 46 45', TRUE, '2026-02-19 19:30:00', '2026-02-19 19:30:00'),
        (217, 'Karim', 'Cherkaoui', 'karim.cherkaoui@exemple.ma', '$2a$10$wnZxEELBgiQuto2fcPS3.eKemcAHCUsTfv/xazipWZmUrGDZLekEy', '06 18 70 03 86', TRUE, '2026-02-22 11:29:00', '2026-02-22 11:29:00'),
        (218, 'Zakaria', 'Alaoui', 'zakaria.alaoui@exemple.ma', '$2a$10$4zY7JAYjbLKlAzEOfesxc.EPFJVA.GJ2x8n0Fa3CuyGj0KykB8Bnm', '07 26 50 93 67', TRUE, '2026-02-28 21:47:00', '2026-02-28 21:47:00'),
        (219, 'Mohamed', 'Hajji', 'mohamed.hajji@exemple.ma', '$2a$10$lb2ImyszmrkRXd7tLlFnkeSFKGCQsh70VebjcjtcsOTwEOFscFMjK', '07 70 78 99 87', TRUE, '2026-03-04 19:06:00', '2026-03-04 19:06:00'),
        (220, 'Laila', 'Ouazzani', 'laila.ouazzani@exemple.ma', '$2a$10$vutag.LdI3OQf.roKzRv.OTlqCsQoYZ1YKSmd6qkCPeW9EcetH5J6', '07 68 28 12 95', TRUE, '2026-03-07 15:53:00', '2026-03-07 15:53:00'),
        (221, 'Chaimae', 'El Amrani', 'chaimae.elamrani@exemple.ma', '$2a$10$QaSeD3iwL0CQnk8tVgl.fOVuOrYJ/DYqSNdNr4yKmJHUJlzF58Siu', '07 88 75 91 29', TRUE, '2026-03-08 12:26:00', '2026-03-08 12:26:00'),
        (222, 'Chaimae', 'El Khatib', 'chaimae.elkhatib2@exemple.ma', '$2a$10$jY.eUchuAHSIeH1v84hei..ZameGoM9dw1EyzFuyc6J9WlO4hkzKS', '06 70 97 66 18', TRUE, '2026-03-08 18:40:00', '2026-03-08 18:40:00'),
        (223, 'Karim', 'El Mansouri', 'karim.elmansouri2@exemple.ma', '$2a$10$BvYblgmP/.7hBsfPw73MWuStANo/sSNuSX7Z9kTqJbfERj1hvFWNe', '07 80 50 65 67', TRUE, '2026-03-09 20:32:00', '2026-03-09 20:32:00'),
        (224, 'Rim', 'Ouazzani', 'rim.ouazzani@exemple.ma', '$2a$10$mYRE91NwOE44dw1qJZSMI.9K5ORl3mIHE2kx0Y2JyMgFLCMO9Rtzi', '06 37 16 49 76', TRUE, '2026-03-12 10:29:00', '2026-03-12 10:29:00'),
        (225, 'Ilyas', 'Kettani', 'ilyas.kettani@exemple.ma', '$2a$10$EugRqJeG4Yrl1/B26EjfyeJf0krA5jgr7GyuLKX0WGXx9aS7df3ci', '06 43 17 11 35', TRUE, '2026-03-17 08:15:00', '2026-03-17 08:15:00'),
        (226, 'Khalid', 'Kettani', 'khalid.kettani@exemple.ma', '$2a$10$VJXFw8uwk1HkUdVKjOUPguLjDzxW4ZjrcxkMpRvDSPD5r0lUO/YL.', '07 45 29 85 30', TRUE, '2026-03-19 21:18:00', '2026-03-19 21:18:00'),
        (227, 'Nour', 'Tahiri', 'nour.tahiri@exemple.ma', '$2a$10$t0fZ02T8.SnCNbB/QFTRq.Icsx9itGJ2ZC.nFd/uhf/6..va2jZHC', '07 99 89 28 50', TRUE, '2026-03-24 16:40:00', '2026-03-24 16:40:00'),
        (228, 'Fatima Zahra', 'Hajji', 'fatimazahra.hajji@exemple.ma', '$2a$10$xBSN0eNb7ZLjKGDiH4F7fersgmA.cNT3EdIglqUF.HoNjt7BsYle6', '07 29 11 42 89', TRUE, '2026-03-26 17:34:00', '2026-03-26 17:34:00'),
        (229, 'Ilyas', 'Berrada', 'ilyas.berrada@exemple.ma', '$2a$10$sBVQdqeFqKkgrUU8H20uZe/mXiv4Vlt7/tKZbkqTVeBXMIn3wMWde', '07 38 93 69 76', TRUE, '2026-03-26 18:20:00', '2026-03-26 18:20:00'),
        (230, 'Ghita', 'Benjelloun', 'ghita.benjelloun@exemple.ma', '$2a$10$C7WmI2h/TByFPsm3tEkkXOYOWdyu8iFaybTALZ.d.KBpM6S1o9TBS', '07 48 60 12 78', TRUE, '2026-03-30 13:47:00', '2026-03-30 13:47:00'),
        (231, 'Chaimae', 'Tazi', 'chaimae.tazi@exemple.ma', '$2a$10$vc/u1iF4HF31H8sXx6cYWOnlkNVF9vwY9i9OK.IFsOD9XiX7n12/W', '07 25 92 62 41', TRUE, '2026-04-01 09:29:00', '2026-04-01 09:29:00'),
        (232, 'Houda', 'El Ouardi', 'houda.elouardi@exemple.ma', '$2a$10$/aHByLIQ8sHkaFNVIN8gbufW8bWi8VpaFTKcFOX1O7spZ9cIpJdfe', '07 74 77 31 01', TRUE, '2026-04-02 19:35:00', '2026-04-02 19:35:00'),
        (233, 'Othmane', 'Fassi', 'othmane.fassi2@exemple.ma', '$2a$10$18OHrUCdc9go9S7HE2J7jePK8ooOiIh35DXgZqDDow3T6dyDLNgT2', '06 78 60 67 87', TRUE, '2026-04-05 14:44:00', '2026-04-05 14:44:00'),
        (234, 'Asmae', 'Bouzidi', 'asmae.bouzidi@exemple.ma', '$2a$10$RQpVTD37r9Tnv9g/g8Brvu3N7t6h5TYdUFUDukzoFUlCq.E1o37zy', '07 18 38 46 79', TRUE, '2026-04-10 15:03:00', '2026-04-10 15:03:00'),
        (235, 'Houda', 'Alaoui', 'houda.alaoui@exemple.ma', '$2a$10$6udLuipy.inhJTkq1/jUpOgFVUszPHuy9s3zRH5iz2rM7SypaDbRu', '06 17 34 47 05', TRUE, '2026-04-12 16:10:00', '2026-04-12 16:10:00'),
        (236, 'Nabil', 'Kettani', 'nabil.kettani@exemple.ma', '$2a$10$7vtVcPjN3G2eEet5IZnsK.DfLBZGV1ROaW/0Cu3kvRy5oHTOCXYoa', '06 71 52 02 18', TRUE, '2026-04-12 20:23:00', '2026-04-12 20:23:00'),
        (237, 'Khadija', 'Benali', 'khadija.benali@exemple.ma', '$2a$10$HoTn/QO5XRMdhv4r96t2ke8v55AhiftCY9/BVd1zcU13RSOKM5n2i', '06 50 61 28 33', TRUE, '2026-04-21 15:13:00', '2026-04-21 15:13:00'),
        (238, 'Nabil', 'Belkadi', 'nabil.belkadi@exemple.ma', '$2a$10$.RNhNCP8WePxfDpckINcP.TDgmKaqb69RpGz8QpoqyzlnZ1l99lV2', '06 86 48 19 61', TRUE, '2026-04-21 17:14:00', '2026-04-21 17:14:00'),
        (239, 'Khadija', 'Benjelloun', 'khadija.benjelloun@exemple.ma', '$2a$10$pFle9G3NneJEZND5Ftx9Puhf0JDs91ZjV79wXjvQo3qi6SOcBYI3m', '06 22 08 68 21', TRUE, '2026-04-26 08:58:00', '2026-04-26 08:58:00'),
        (240, 'Zakaria', 'Naciri', 'zakaria.naciri@exemple.ma', '$2a$10$m.wzIA/YP6w9jdngyxhx4uIp4CU4xBDtwf6SdxMy34vD1Ec3yOTGa', '06 32 43 12 65', TRUE, '2026-04-26 16:37:00', '2026-04-26 16:37:00'),
        (241, 'Karim', 'El Mansouri', 'karim.elmansouri@exemple.ma', '$2a$10$4kCn43w534kf58YTn9mpZeWIvQ4OlmsMPulFnWywuO1.sbP/qB4..', '06 82 76 70 58', TRUE, '2026-05-04 14:34:00', '2026-05-04 14:34:00'),
        (242, 'Hicham', 'Zouhair', 'hicham.zouhair@exemple.ma', '$2a$10$08SW56vsbBnF2PeCchd3xum.ry38qkhq2hqptwmhfsLw0T4tICKAe', '07 74 82 43 35', TRUE, '2026-05-08 20:16:00', '2026-05-08 20:16:00'),
        (243, 'Ilyas', 'Idrissi', 'ilyas.idrissi2@exemple.ma', '$2a$10$g7oVKFw3SS6adylQlRC4vOCY.mien7j7BxVD/6n2vL2Qger/y81Wm', '06 26 03 05 08', TRUE, '2026-05-09 08:17:00', '2026-05-09 08:17:00'),
        (244, 'Omar', 'Zouhair', 'omar.zouhair@exemple.ma', '$2a$10$tbCim/sE8ObOkBZVHEqUB.WimlgTNO0wch/2/KHnDOuX8.Oa7r/kO', '06 92 97 16 80', TRUE, '2026-05-11 11:47:00', '2026-05-11 11:47:00'),
        (245, 'Meryem', 'Benali', 'meryem.benali@exemple.ma', '$2a$10$BlCNxzTJh5HjWdGQ8swPKewd4Tw15IdKFsVra04GPHZOHUOmSRv/u', '06 40 39 09 73', TRUE, '2026-05-11 20:05:00', '2026-05-11 20:05:00'),
        (246, 'Aya', 'Benjelloun', 'aya.benjelloun@exemple.ma', '$2a$10$qbJAIpTyBuiNcI2gFGaEYe4S.sbkqI/evYrX1R5m5.E7gR08F4/Aa', '07 28 79 80 87', TRUE, '2026-05-13 09:55:00', '2026-05-13 09:55:00'),
        (247, 'Mehdi', 'El Amrani', 'mehdi.elamrani@exemple.ma', '$2a$10$THDR/7JY8gVPWkmhVguq6.Ck4N8ryMbgqr2TnnS..huFzKa0veZEy', '07 20 94 26 73', TRUE, '2026-05-23 12:02:00', '2026-05-23 12:02:00'),
        (248, 'Yasmine', 'Alaoui', 'yasmine.alaoui@exemple.ma', '$2a$10$JqrizvebseVlc.2nfL.Jz.UBr7OW6nUMiqCS8PjgHmhMo5hNCGtiy', '06 93 35 92 30', TRUE, '2026-05-24 11:57:00', '2026-05-24 11:57:00'),
        (249, 'Meryem', 'Benjelloun', 'meryem.benjelloun2@exemple.ma', '$2a$10$pSHOgqTSeJ0o4bTX2Jt42.dfdJcuX/MoTYjKR5tMJsDqaWKVedNSa', '06 83 83 13 93', TRUE, '2026-06-02 21:34:00', '2026-06-02 21:34:00'),
        (250, 'Meryem', 'Sqalli', 'meryem.sqalli@exemple.ma', '$2a$10$XvjYZY8YNgWfWK2jFNWpEeoSnq379rEuQdlP/Sqeq0RNTKvvFRZ8S', '06 86 84 73 90', TRUE, '2026-06-04 10:12:00', '2026-06-04 10:12:00'),
        (251, 'Nabil', 'El Ouardi', 'nabil.elouardi@exemple.ma', '$2a$10$Qdy9nhJWYeYT81lW89BaBu1DJQfejbbLBg7MRFN5a7/Np/VMSLaw.', '06 24 24 50 56', TRUE, '2026-06-04 11:51:00', '2026-06-04 11:51:00'),
        (252, 'Zakaria', 'El Khatib', 'zakaria.elkhatib@exemple.ma', '$2a$10$jY/6wqiM7ivWb.WKdWqqk.vlddgMu9mD9uyvCBlv3u/D6b72S2/xq', '07 34 07 35 45', TRUE, '2026-06-10 11:05:00', '2026-06-10 11:05:00'),
        (253, 'Ilyas', 'Fassi', 'ilyas.fassi@exemple.ma', '$2a$10$3D/ZTU0VP212fgU9k8NaI.6p3pvmplAhiXm8cPEKqPSFXnjKi1dGC', '07 76 88 63 09', TRUE, '2026-06-10 13:26:00', '2026-06-10 13:26:00'),
        (254, 'Aya', 'Bouzidi', 'aya.bouzidi@exemple.ma', '$2a$10$IRS2BJU.tGKULxOVlH9VJuN9895v3CjpnnjPgZrUEDvJKneJXx62m', '06 41 04 92 33', TRUE, '2026-06-11 09:10:00', '2026-06-11 09:10:00'),
        (255, 'Omar', 'Moussaoui', 'omar.moussaoui@exemple.ma', '$2a$10$ciUQ3nrDZ1ZOHQ.ILNaBieoRRQVo5yNHLwY6D5aMBH6f.eJnxHDNa', '07 49 83 01 84', TRUE, '2026-06-14 16:54:00', '2026-06-14 16:54:00'),
        (256, 'Karim', 'Zouhair', 'karim.zouhair@exemple.ma', '$2a$10$chPJHrbXiPdF2jwnGuel1eFmwvaZtL7GzZ4OBzRSvQd6oNMyIjNXm', '07 34 14 81 41', TRUE, '2026-06-15 18:31:00', '2026-06-15 18:31:00'),
        (257, 'Anas', 'Lahlou', 'anas.lahlou@exemple.ma', '$2a$10$LylRp9ester3RLh7LPTfzuogUEwrmJn04nso9Q8t1wu0r5OVJQgFq', '06 72 27 47 69', TRUE, '2026-06-17 16:54:00', '2026-06-17 16:54:00'),
        (258, 'Salma', 'Benjelloun', 'salma.benjelloun@exemple.ma', '$2a$10$7SFB0d.7t44QL2P7/XkfKep37iPmN0ERbZBCmyZePASDwAvx6Hine', '07 59 91 87 04', FALSE, '2026-06-18 18:11:00', '2026-06-18 18:11:00'),
        (259, 'Karim', 'Fassi', 'karim.fassi@exemple.ma', '$2a$10$EZfbaccICc1AUZBVoL.wuuDrlgw10O7DvExyfCJX/nnvtsY1ucSzK', '06 38 33 14 11', TRUE, '2026-06-21 16:46:00', '2026-06-21 16:46:00'),
        (260, 'Nour', 'El Khatib', 'nour.elkhatib@exemple.ma', '$2a$10$R5bD382mn9HuVUAGFEu4Ju07ORYV3xTpjtfgUGfE3bsTACYQhafBu', '06 14 88 99 37', TRUE, '2026-06-24 18:33:00', '2026-06-24 18:33:00'),
        (261, 'Mohamed', 'El Mansouri', 'mohamed.elmansouri@exemple.ma', '$2a$10$dgTDmprCeuIO7XdH9qSzkeNyPbCj.hiyY.VGx2ll0PNJ4uaPuxMPO', '07 54 99 69 48', TRUE, '2026-06-27 08:11:00', '2026-06-27 08:11:00'),
        (262, 'Omar', 'El Amrani', 'omar.elamrani@exemple.ma', '$2a$10$L3b2OazOBFnLFEMrSA5PjuURP5ILcgyHzP6xq1OHOBCir5YIof/Ia', '06 59 33 06 15', TRUE, '2026-06-27 20:48:00', '2026-06-27 20:48:00'),
        (263, 'Soufiane', 'Zouhair', 'soufiane.zouhair@exemple.ma', '$2a$10$ByFugusdbiDK8AHpgdEj4urbsRX8iKTOMIPHS3AUqsmY2QBabJeea', '07 41 89 72 46', TRUE, '2026-07-08 08:38:00', '2026-07-08 08:38:00'),
        (264, 'Ghita', 'Tazi', 'ghita.tazi@exemple.ma', '$2a$10$A25dGgV8xbriOJbwMbW5ceDefMYFMGdqtaQNpRw7VAp2V9wIbw3MK', '06 15 03 25 70', TRUE, '2026-07-08 15:57:00', '2026-07-08 15:57:00'),
        (265, 'Zineb', 'Bouzidi', 'zineb.bouzidi@exemple.ma', '$2a$10$Ih/e4rmJf5fLoD4aaCAuG.wYv/5gudmfVBuPtGa3heUPMd2zONGMi', '06 72 68 01 96', TRUE, '2026-07-11 12:28:00', '2026-07-11 12:28:00'),
        (266, 'Soufiane', 'Berrada', 'soufiane.berrada@exemple.ma', '$2a$10$FdYqmR1Z6YzkFLisljizaOlGm2mukA/df/CJ70wVAepFl/uiHyOQe', '07 24 60 15 59', TRUE, '2026-07-11 17:32:00', '2026-07-11 17:32:00'),
        (267, 'Othmane', 'Belkadi', 'othmane.belkadi@exemple.ma', '$2a$10$L9n5T92iOBe71QMc3M8/f.ZFsN81aack54YvtDZGUQYD7JEWFpPH6', '06 78 33 06 17', TRUE, '2026-07-16 16:09:00', '2026-07-16 16:09:00'),
        (268, 'Rim', 'Alaoui', 'rim.alaoui2@exemple.ma', '$2a$10$oQcmKX8WGDtbSTho4iwqtui2XdP59Kmw4XvvLHrKMRT7G5ZED4v62', '07 83 19 78 13', TRUE, '2026-07-19 16:29:00', '2026-07-19 16:29:00'),
        (269, 'Hicham', 'Sqalli', 'hicham.sqalli@exemple.ma', '$2a$10$Y7RSJzP9ZtHw9Pk96GcZUOHVsNOcijkJdRIZrxU46vs6oxD2c5QwS', '07 64 98 89 91', TRUE, '2026-07-19 19:34:00', '2026-07-19 19:34:00'),
        (270, 'Rim', 'Alaoui', 'rim.alaoui@exemple.ma', '$2a$10$06qPJTTYPZg0vncqfaOrae2dakafvWZhzMK7lLjOcQWTqcR1cR9Ge', '07 33 58 29 03', TRUE, '2026-07-23 19:37:00', '2026-07-23 19:37:00'),
        (271, 'Nour', 'Haddad', 'nour.haddad@exemple.ma', '$2a$10$.yNlV0NcmhkGeWuEmTWhq.3okC079TtpDEZMIi/fh/ij/LPbp/O9y', '07 16 37 60 62', TRUE, '2026-07-27 08:56:00', '2026-07-27 08:56:00'),
        (272, 'Adam', 'Amrani', 'adam.amrani@exemple.ma', '$2a$10$PeH9W8Df8H3PmF7N377.Tub8uvauaoRZ0Z9Hs2GfAB.NZDrm4mq3C', '07 18 23 31 82', TRUE, '2026-07-28 09:03:00', '2026-07-28 09:03:00'),
        (273, 'Khalid', 'Hajji', 'khalid.hajji@exemple.ma', '$2a$10$FgmDJrPPypidUFTgr33frucxgQ7eAyaNZvqp9cMi7dCMgkofEkFHG', '07 34 01 46 42', TRUE, '2026-07-31 09:24:00', '2026-07-31 09:24:00'),
        (274, 'Oumaima', 'Cherkaoui', 'oumaima.cherkaoui2@exemple.ma', '$2a$10$xKs2BgvFU7fOsqv8B8ZQZuymHwiBXbOh0el9RZaSib9Gzrfz/qolu', '07 79 61 32 37', TRUE, '2026-08-09 10:25:00', '2026-08-09 10:25:00'),
        (275, 'Anas', 'El Khatib', 'anas.elkhatib@exemple.ma', '$2a$10$fjkNWHdHnUsWBwbYZ3dg8.dB6T7h.qvkI.HBLAv.QXjx20//3FhHa', '06 62 34 10 80', TRUE, '2026-08-11 10:50:00', '2026-08-11 10:50:00'),
        (276, 'Karim', 'Benjelloun', 'karim.benjelloun@exemple.ma', '$2a$10$Mt.AuI3tlxISgwwGbfSiqOepjvSp9XKAqE.XS6MWM8xn3ch0Vu2tm', '06 75 88 47 47', TRUE, '2026-08-12 15:52:00', '2026-08-12 15:52:00'),
        (277, 'Rim', 'Saidi', 'rim.saidi@exemple.ma', '$2a$10$Hpgcc2dYXLI9nQu8MOHSme7PnzzDXrCRypNewoPz3cUacOj3UQqQa', '06 73 19 47 13', TRUE, '2026-08-15 13:39:00', '2026-08-15 13:39:00'),
        (278, 'Hiba', 'Haddad', 'hiba.haddad@exemple.ma', '$2a$10$h4loOZPXGpdIZv359cXbaOQbd9/UzIMVYB./SPBEXzt4Wydye6D7G', '07 39 72 36 23', TRUE, '2026-08-16 13:41:00', '2026-08-16 13:41:00'),
        (279, 'Zineb', 'Bennani', 'zineb.bennani@exemple.ma', '$2a$10$logxDXYMGmuDXG3FNV.roeHKwUKNeQcEZEPkoe1ToTXjGS64y98HO', '06 19 26 57 01', TRUE, '2026-08-29 17:56:00', '2026-08-29 17:56:00'),
        (280, 'Oumaima', 'Cherkaoui', 'oumaima.cherkaoui@exemple.ma', '$2a$10$UIg.4X/.mo256KXcCDlY.uCgYIY29s4EO/A.3WOHbtZ8JvLreg/aO', '07 35 52 41 17', TRUE, '2026-09-01 13:09:00', '2026-09-01 13:09:00'),
        (281, 'Soufiane', 'Bouzidi', 'soufiane.bouzidi@exemple.ma', '$2a$10$DnwO6TmdgF/hTXuWUMaq2u2kln7x.9jWljVDquW4Ig3wA0DfVk02i', '06 11 41 13 55', TRUE, '2026-09-02 14:55:00', '2026-09-02 14:55:00'),
        (282, 'Khadija', 'Tazi', 'khadija.tazi2@exemple.ma', '$2a$10$38oHLMS1A7B2bGBpe2HQ0O5qWZLZDvsm0KWgvlBmVZt0GNl/h9b.u', '07 73 18 99 95', FALSE, '2026-09-03 08:38:00', '2026-09-03 08:38:00'),
        (283, 'Houda', 'Naciri', 'houda.naciri@exemple.ma', '$2a$10$SQvWKPsIPZRtkC/dYId4tOGXpnS5DZOpI3SA0HMSCDOC6oJ8F7UV.', '07 78 61 62 06', TRUE, '2026-09-05 15:35:00', '2026-09-05 15:35:00'),
        (284, 'Nabil', 'Tahiri', 'nabil.tahiri@exemple.ma', '$2a$10$16C47cTYJRTVxwUs3RUoqeOKFXR0qWCd1BkBiUUEXIGqXkoJPM7X2', '06 89 39 82 19', TRUE, '2026-09-11 17:58:00', '2026-09-11 17:58:00'),
        (285, 'Omar', 'El Mansouri', 'omar.elmansouri@exemple.ma', '$2a$10$l9VHmjcl/GVqKkm/wzc75uJceWYgoGAgGp2KowWco8A929BH0T7Nq', '07 41 14 51 65', TRUE, '2026-09-13 08:33:00', '2026-09-13 08:33:00'),
        (286, 'Nour', 'Lahlou', 'nour.lahlou@exemple.ma', '$2a$10$JI1NxaPeDpzBo/9qbFycFe7Teai8zdwGIIO8M7SVPhjMUvlzENsQi', '06 54 60 99 63', TRUE, '2026-09-17 20:46:00', '2026-09-17 20:46:00'),
        (287, 'Ghita', 'Haddad', 'ghita.haddad@exemple.ma', '$2a$10$zRhKYOAEGg.lCgrYIsbgYeGSY6qKDr/d0oUynMxaVoQtHzIQMW8Xq', '06 34 06 55 39', TRUE, '2026-09-18 18:40:00', '2026-09-18 18:40:00'),
        (288, 'Kenza', 'El Ouardi', 'kenza.elouardi@exemple.ma', '$2a$10$r9ijqwPBx9seuEa/l/tK..aKFAZ9WiXtUviLRiV08JTMFHSowTIOO', '06 98 13 40 02', TRUE, '2026-09-19 09:16:00', '2026-09-19 09:16:00'),
        (289, 'Nabil', 'El Khatib', 'nabil.elkhatib@exemple.ma', '$2a$10$gwNbxlvE6vEU.TjZ8tePbuVoo9DMYLiJWEDqTPkqJyLKtWt90U/vC', '06 81 07 32 94', TRUE, '2026-09-19 11:14:00', '2026-09-19 11:14:00'),
        (290, 'Nour', 'Moussaoui', 'nour.moussaoui@exemple.ma', '$2a$10$EujiUNKezinQSy0mRHCTV.k4hPgDgt6xKoWI.paNJrsh4LiKaoWTa', '07 56 12 90 15', TRUE, '2026-09-23 20:55:00', '2026-09-23 20:55:00'),
        (291, 'Ghita', 'Chraibi', 'ghita.chraibi@exemple.ma', '$2a$10$KYaEi2xlgYxG5.1.Ep7/he/eaw.5SYr1bZu3WnWbODi8HrPiXI5ze', '06 91 39 11 01', TRUE, '2026-09-25 12:06:00', '2026-09-25 12:06:00'),
        (292, 'Rim', 'El Ouardi', 'rim.elouardi@exemple.ma', '$2a$10$mXweMiaKNvMWlPilsrd0muHxbwGffXVjOyfn.dCsRodizvEi6kfAK', '07 27 16 72 45', TRUE, '2026-09-26 13:54:00', '2026-09-26 13:54:00'),
        (293, 'Ghita', 'Moussaoui', 'ghita.moussaoui@exemple.ma', '$2a$10$2MjBYA1DHkrmvLYPJ88OIe1RWaHLrsd9YQtceDohkxJny4UHJHQHe', '06 18 11 02 55', TRUE, '2026-09-27 14:10:00', '2026-09-27 14:10:00'),
        (294, 'Nour', 'Kettani', 'nour.kettani@exemple.ma', '$2a$10$D5FHUgbyaz/77EXi66B6HOxrjXQ1aujQ0I462vJ3u.6f7QgrVQAR2', '06 15 15 36 79', TRUE, '2026-09-27 18:08:00', '2026-09-27 18:08:00'),
        (295, 'Reda', 'Zouhair', 'reda.zouhair@exemple.ma', '$2a$10$CFDiMF6zi/7ZYVEr9MtAq.dzkcrDhL7uYSBAgbzPsRGrns2tNizKq', '07 85 44 27 80', TRUE, '2026-09-29 14:56:00', '2026-09-29 14:56:00'),
        (296, 'Sara', 'Saidi', 'sara.saidi@exemple.ma', '$2a$10$tKJLVF3AaYqsI6KWwXGc2Oda0HgpDAhgmgI7wVLwrNZmMn/qvWESe', '06 34 24 07 82', TRUE, '2026-09-29 19:40:00', '2026-09-29 19:40:00'),
        (297, 'Imane', 'Saidi', 'imane.saidi@exemple.ma', '$2a$10$UX7h.sSlsPCqmJuWz7Ds8uaxtLVRO7CDTAqZ9ezvg.zvUIYvHFgfK', '06 57 20 46 06', TRUE, '2026-10-01 08:02:00', '2026-10-01 08:02:00'),
        (298, 'Hiba', 'Benali', 'hiba.benali@exemple.ma', '$2a$10$fml5PsxqEVO7dwd5JWbTQe21LflXB.ZJ/j5Z7VSKQs.2kvLWwO5n.', '07 76 10 82 63', TRUE, '2026-10-04 09:20:00', '2026-10-04 09:20:00'),
        (299, 'Anas', 'Filali', 'anas.filali@exemple.ma', '$2a$10$VbMySbFL0Il0nV7SKm4Dd.xnANhwQykCObuFrMmwJV.ywM0YzSC.C', '07 47 90 96 34', TRUE, '2026-10-05 13:51:00', '2026-10-05 13:51:00'),
        (300, 'Chaimae', 'El Khatib', 'chaimae.elkhatib@exemple.ma', '$2a$10$W7U6FChSqBKYUjnafgeIqeteGxoW6lz1HPNW5/1xzopMwQ7lNKN3.', '06 24 10 94 47', TRUE, '2026-10-05 19:35:00', '2026-10-05 19:35:00'),
        (301, 'Kenza', 'Fassi', 'kenza.fassi@exemple.ma', '$2a$10$.veH7eMN.iPFsBtEcOVaMuVHQjtr0AXAwvaNaBF24Ia5HxQNSSIMK', '06 45 95 82 74', TRUE, '2026-10-10 10:02:00', '2026-10-10 10:02:00'),
        (302, 'Anas', 'Idrissi', 'anas.idrissi@exemple.ma', '$2a$10$t1imm1/SQkpx9pT4WfRKyuAxK64xsDN9/2jN7qc8.WuoswE4MVyDC', '06 91 32 93 84', TRUE, '2026-10-10 14:27:00', '2026-10-10 14:27:00'),
        (303, 'Nadia', 'Amrani', 'nadia.amrani@exemple.ma', '$2a$10$qu2qncnYyXG015JJLLOHo.ULpSW8LUc4KsVlv6gwe.6jCQY1tqMEO', '07 36 00 03 74', TRUE, '2026-10-10 17:52:00', '2026-10-10 17:52:00'),
        (304, 'Asmae', 'El Mansouri', 'asmae.elmansouri2@exemple.ma', '$2a$10$r1BFn8S8zBQxKxQk.tr//OQX1mO5rhIQEUN923BMqmuerFOVtyUoK', '06 39 53 21 43', TRUE, '2026-10-14 10:27:00', '2026-10-14 10:27:00'),
        (305, 'Karim', 'Tahiri', 'karim.tahiri@exemple.ma', '$2a$10$8dd3hJ421.R.MpLLpAdkhuWE5RmT2n578zTiUMYLvrqIzW.7Jv3lO', '06 34 56 80 93', TRUE, '2026-10-20 09:26:00', '2026-10-20 09:26:00');

    IF empty_catalogue THEN
        -- Let the database allocate IDs and reject duplicate emails atomically.
        INSERT INTO users (first_name, last_name, email, password_hash, phone, is_active, created_at, updated_at)
        SELECT first_name, last_name, email, password_hash, phone, is_active, created_at, updated_at
        FROM autoloc_demo_users
        ORDER BY id;
    ELSE
        -- Recognize the earlier seed_base_data.sql fixtures by their catalogue
        -- and account identities. Keep those rows and their roles as they are.
        IF ((SELECT COUNT(*) FROM vehicle_categories WHERE (id, name) IN
                ((1, 'Économique'), (2, 'Citadine'), (3, 'Compacte'), (4, 'SUV'), (5, 'Utilitaire'))) <> 5
            AND (SELECT COUNT(*) FROM vehicle_categories WHERE (id, name) IN
                ((1, 'Berline Prestige'), (2, 'Berline Premium'), (3, 'Sport & Grand Tourisme'),
                 (4, 'SUV Prestige'), (5, 'Van & Aventure Premium'))) <> 5)
            OR (SELECT COUNT(*) FROM equipment WHERE (id, name) IN
                ((1, 'GPS'), (2, 'Siège enfant'), (3, 'Conducteur supplémentaire'))) <> 3
            OR (SELECT COUNT(*) FROM vehicles WHERE id BETWEEN 1 AND 60) <> 60
            OR EXISTS (
                SELECT 1 FROM autoloc_demo_users s
                LEFT JOIN users u ON u.email = s.email
                LEFT JOIN user_roles ur ON ur.user_id = u.id AND ur.role_id = (
                    SELECT id FROM roles WHERE code = CASE
                        WHEN s.id = 1 THEN 'ADMIN' WHEN s.id <= 5 THEN 'AGENT' ELSE 'CUSTOMER' END
                )
                WHERE ur.user_id IS NULL
            ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Existing catalogue differs from the AutoLoc demo catalogue';
        END IF;
        IF (SELECT COUNT(*) FROM rentals WHERE status = 'RETURNED') >= 1000 THEN
            DROP TEMPORARY TABLE autoloc_demo_user_ids, autoloc_demo_users;
            COMMIT;
            SELECT 'AutoLoc rental history is already present.' AS seed_status;
            LEAVE demo_seed;
        END IF;
        IF EXISTS (SELECT 1 FROM reservations LIMIT 1) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Existing bookings prevent adding demo history to this catalogue';
        END IF;
    END IF;

    INSERT INTO autoloc_demo_user_ids (seed_id, user_id)
    SELECT s.id, u.id FROM autoloc_demo_users s JOIN users u ON u.email = s.email;

    IF empty_catalogue THEN
        INSERT INTO user_roles (user_id, role_id)
        SELECT u.user_id, r.id FROM autoloc_demo_user_ids u JOIN roles r ON r.code = CASE
            WHEN u.seed_id = 1 THEN 'ADMIN' WHEN u.seed_id <= 5 THEN 'AGENT' ELSE 'CUSTOMER' END;

        CREATE TEMPORARY TABLE autoloc_demo_profiles LIKE customer_profiles;
        -- 7. Customer profiles (only users with the CUSTOMER role)
        INSERT INTO autoloc_demo_profiles (user_id, driving_licence_no, licence_expiry_date, address) VALUES
            (6, 'B334130', '2033-06-03', '160 Avenue Annakhil, Meknès'),
            (7, 'B216115', '2036-12-28', '26 Rue Oued Sebou, Casablanca'),
            (8, 'F250119', '2032-07-16', '106 Avenue Annakhil, Meknès'),
            (9, 'H668977', '2028-02-14', '178 Boulevard Hassan II, Rabat'),
            (10, 'F336843', '2030-03-06', '173 Rue Al Fourat, Casablanca'),
            (11, 'D646674', '2033-10-02', '111 Rue Moulay Ismail, Casablanca'),
            (12, 'J814227', '2031-09-15', '35 Boulevard Hassan II, Tanger'),
            (13, 'G761170', '2029-09-13', '156 Avenue des FAR, Rabat'),
            (14, 'D785941', '2029-04-07', '139 Avenue Mohammed V, Casablanca'),
            (15, 'C166174', '2029-05-10', '152 Rue Moulay Ismail, Tanger'),
            (16, 'G731183', '2036-08-18', '53 Avenue Allal Ben Abdellah, Casablanca'),
            (17, 'F430274', '2030-07-18', '156 Rue Moulay Ismail, Agadir'),
            (18, 'E867511', '2036-04-23', '104 Avenue Allal Ben Abdellah, Fès'),
            (19, 'B384253', '2028-11-20', '99 Rue Ibn Sina, Agadir'),
            (20, 'E475536', '2032-01-02', '160 Avenue Mohammed V, Agadir'),
            (21, 'B673942', '2033-02-09', '51 Rue Ibn Sina, Marrakech'),
            (22, 'J551965', '2031-10-12', '60 Rue Al Fourat, Kénitra'),
            (23, 'F765551', '2027-03-14', '6 Rue Oued Sebou, Rabat'),
            (24, 'G445499', '2028-01-28', '175 Avenue Mohammed V, Marrakech'),
            (25, 'D854214', '2028-05-22', '19 Rue Oued Sebou, Marrakech'),
            (26, 'F662854', '2031-01-28', '44 Rue Oued Sebou, Marrakech'),
            (27, 'F507579', '2035-02-24', '98 Boulevard Zerktouni, Tanger'),
            (28, 'F983149', '2032-12-18', '95 Boulevard Hassan II, Casablanca'),
            (29, 'J836465', '2031-03-07', '10 Rue Ibn Sina, Marrakech'),
            (30, 'C727191', '2034-07-01', '130 Rue Al Fourat, Meknès'),
            (31, 'G961038', '2031-03-20', '111 Avenue des FAR, Marrakech'),
            (32, 'H147594', '2029-02-19', '50 Avenue Allal Ben Abdellah, Agadir'),
            (33, 'F872008', '2034-06-14', '118 Rue Moulay Ismail, Casablanca'),
            (34, 'H167418', '2035-05-20', '128 Boulevard Zerktouni, Fès'),
            (35, 'F790883', '2028-03-08', '161 Avenue Allal Ben Abdellah, Casablanca'),
            (36, 'H450407', '2030-03-01', '118 Rue Al Fourat, Casablanca'),
            (37, 'D686377', '2029-05-31', '92 Avenue Mohammed V, Tanger'),
            (38, 'K387874', '2027-06-15', '63 Rue Ibn Sina, Marrakech'),
            (39, 'G384580', '2034-11-02', '161 Avenue des FAR, Casablanca'),
            (40, 'D311301', '2033-03-16', '18 Avenue Allal Ben Abdellah, Oujda'),
            (41, 'K852693', '2028-06-04', '178 Avenue Allal Ben Abdellah, Agadir'),
            (42, 'A856734', '2027-06-02', '42 Rue Moulay Ismail, Tétouan'),
            (43, 'H642938', '2036-01-07', '20 Avenue Annakhil, Agadir'),
            (44, 'G175331', '2036-05-05', '73 Rue Al Fourat, Marrakech'),
            (45, 'C334886', '2033-03-04', '70 Boulevard Zerktouni, Rabat'),
            (46, 'J321541', '2034-08-11', '70 Rue Oued Sebou, Agadir'),
            (47, 'B758990', '2032-11-05', '109 Rue Moulay Ismail, Oujda'),
            (48, 'F500860', '2030-02-18', '29 Rue Oued Sebou, Marrakech'),
            (49, 'E596758', '2032-02-04', '9 Rue Al Fourat, Fès'),
            (50, 'C115554', '2028-09-25', '35 Rue Al Fourat, Tanger'),
            (51, 'H649310', '2035-12-27', '53 Boulevard Zerktouni, Fès'),
            (52, 'E411680', '2033-05-20', '39 Boulevard Zerktouni, Rabat'),
            (53, 'C524984', '2028-02-24', '176 Rue Ibn Sina, Rabat'),
            (54, 'F240845', '2036-08-25', '101 Boulevard Hassan II, Rabat'),
            (55, 'H915751', '2031-11-07', '170 Avenue des FAR, Casablanca'),
            (56, 'K943584', '2029-08-24', '151 Avenue Annakhil, Rabat'),
            (57, 'C745721', '2031-04-28', '126 Rue Al Fourat, Casablanca'),
            (58, 'G827299', '2030-05-22', '116 Avenue des FAR, Casablanca'),
            (59, 'J346732', '2036-01-29', '157 Avenue Mohammed V, Marrakech'),
            (60, 'F558585', '2030-01-20', '36 Boulevard Zerktouni, Agadir'),
            (61, 'A212122', '2036-10-18', '105 Rue Oued Sebou, Agadir'),
            (62, 'C508358', '2034-06-03', '74 Rue Moulay Ismail, Agadir'),
            (63, 'D493161', '2029-06-04', '30 Rue Ibn Sina, Agadir'),
            (64, 'A884386', '2035-02-23', '75 Avenue Annakhil, Marrakech'),
            (65, 'E328298', '2027-04-13', '20 Avenue Mohammed V, Rabat'),
            (66, 'K559691', '2029-04-30', '12 Rue Al Fourat, Marrakech'),
            (67, 'D970326', '2033-06-19', '77 Avenue des FAR, Rabat'),
            (68, 'G433977', '2035-05-15', '9 Boulevard Hassan II, Meknès'),
            (69, 'J832245', '2036-04-30', '103 Avenue Allal Ben Abdellah, Marrakech'),
            (70, 'E195514', '2030-03-21', '17 Rue Al Fourat, Casablanca'),
            (71, 'H279152', '2030-08-31', '158 Avenue Mohammed V, Kénitra'),
            (72, 'A200236', '2034-07-20', '57 Rue Oued Sebou, Casablanca'),
            (73, 'B398101', '2029-09-02', '1 Boulevard Hassan II, Tanger'),
            (74, 'C206599', '2030-04-21', '8 Avenue des FAR, Fès'),
            (75, 'G710705', '2035-04-01', '46 Rue Moulay Ismail, Meknès'),
            (76, 'A982809', '2028-09-23', '95 Rue Al Fourat, Marrakech'),
            (77, 'F972078', '2031-09-22', '100 Avenue Annakhil, Tétouan'),
            (78, 'B588876', '2027-04-26', '21 Rue Al Fourat, Fès'),
            (79, 'H383736', '2027-06-12', '4 Rue Al Fourat, Casablanca'),
            (80, 'K638798', '2034-01-22', '77 Avenue Allal Ben Abdellah, Casablanca'),
            (81, 'E534664', '2030-06-23', '15 Boulevard Hassan II, Tétouan'),
            (82, 'J989649', '2029-01-24', '11 Rue Oued Sebou, Casablanca'),
            (83, 'G387007', '2035-04-18', '114 Rue Al Fourat, Marrakech'),
            (84, 'B859858', '2033-09-14', '87 Avenue Mohammed V, Casablanca'),
            (85, 'B149335', '2033-02-10', '110 Boulevard Hassan II, Marrakech'),
            (86, 'J931756', '2030-05-13', '85 Avenue Allal Ben Abdellah, Rabat'),
            (87, 'B501798', '2032-07-31', '89 Rue Ibn Sina, Casablanca'),
            (88, 'B919502', '2030-12-06', '101 Avenue Annakhil, Agadir'),
            (89, 'D153595', '2027-12-13', '44 Avenue Annakhil, Casablanca'),
            (90, 'A393986', '2034-10-09', '46 Rue Ibn Sina, Agadir'),
            (91, 'C368393', '2027-10-16', '115 Avenue Allal Ben Abdellah, Rabat'),
            (92, 'J309047', '2034-05-09', '87 Avenue Allal Ben Abdellah, Tanger'),
            (93, 'B110649', '2030-03-18', '154 Avenue Allal Ben Abdellah, Fès'),
            (94, 'F426474', '2030-01-06', '62 Rue Al Fourat, Tanger'),
            (95, 'J218271', '2032-10-03', '84 Rue Ibn Sina, Rabat'),
            (96, 'H562517', '2035-10-04', '38 Avenue Mohammed V, Fès'),
            (97, 'B631236', '2028-10-23', '151 Boulevard Hassan II, Casablanca'),
            (98, 'F625611', '2030-12-30', '65 Avenue Allal Ben Abdellah, Fès'),
            (99, 'E388398', '2029-05-30', '93 Boulevard Hassan II, Agadir'),
            (100, 'J716515', '2030-07-05', '116 Avenue Mohammed V, Fès'),
            (101, 'E196167', '2034-03-16', '56 Rue Al Fourat, Fès'),
            (102, 'K408485', '2028-05-16', '48 Rue Al Fourat, Agadir'),
            (103, 'H514878', '2030-03-18', '4 Boulevard Zerktouni, Rabat'),
            (104, 'J982489', '2027-03-22', '91 Rue Moulay Ismail, Agadir'),
            (105, 'K646112', '2029-09-18', '86 Rue Ibn Sina, Rabat'),
            (106, 'A659326', '2027-07-02', '179 Rue Moulay Ismail, Casablanca'),
            (107, 'H767954', '2028-10-10', '122 Rue Moulay Ismail, Marrakech'),
            (108, 'J279186', '2028-08-15', '8 Rue Ibn Sina, Agadir'),
            (109, 'H789842', '2032-05-18', '88 Boulevard Zerktouni, Fès'),
            (110, 'G777122', '2028-01-29', '114 Rue Moulay Ismail, Tanger'),
            (111, 'E429619', '2028-05-03', '71 Avenue des FAR, Agadir'),
            (112, 'B611207', '2031-10-27', '56 Rue Al Fourat, Fès'),
            (113, 'C633475', '2029-12-06', '37 Avenue Allal Ben Abdellah, Rabat'),
            (114, 'E583916', '2029-12-29', '131 Avenue Mohammed V, Casablanca'),
            (115, 'G518854', '2034-08-13', '85 Avenue Allal Ben Abdellah, Rabat'),
            (116, 'C113340', '2034-07-03', '69 Avenue Annakhil, Casablanca'),
            (117, 'B344661', '2028-12-30', '161 Rue Ibn Sina, Casablanca'),
            (118, 'H948629', '2027-05-27', '106 Rue Moulay Ismail, Tanger'),
            (119, 'J221309', '2032-03-27', '141 Avenue Mohammed V, Meknès'),
            (120, 'K440889', '2027-11-16', '170 Boulevard Zerktouni, Marrakech'),
            (121, 'F930833', '2032-03-23', '123 Avenue Mohammed V, Casablanca'),
            (122, 'A886455', '2030-05-10', '74 Boulevard Hassan II, Marrakech'),
            (123, 'G180802', '2034-07-07', '20 Avenue Mohammed V, Marrakech'),
            (124, 'K386382', '2027-04-23', '126 Boulevard Hassan II, Agadir'),
            (125, 'C352833', '2033-01-03', '127 Avenue des FAR, Casablanca'),
            (126, 'K397220', '2033-05-17', '15 Rue Al Fourat, Tanger'),
            (127, 'B938241', '2034-01-20', '128 Rue Ibn Sina, Casablanca'),
            (128, 'K263424', '2027-05-15', '57 Avenue Mohammed V, Marrakech'),
            (129, 'G706210', '2035-09-16', '107 Avenue Allal Ben Abdellah, Rabat'),
            (130, 'K122033', '2030-05-29', '61 Boulevard Hassan II, Fès'),
            (131, 'C686832', '2034-02-05', '92 Rue Oued Sebou, Casablanca'),
            (132, 'H191709', '2028-01-02', '4 Avenue Allal Ben Abdellah, Casablanca'),
            (133, 'B653268', '2034-03-28', '145 Boulevard Hassan II, Oujda'),
            (134, 'C303617', '2033-08-05', '175 Boulevard Hassan II, Tanger'),
            (135, 'D776618', '2027-05-15', '36 Rue Oued Sebou, Marrakech'),
            (136, 'J129797', '2035-10-27', '139 Avenue Annakhil, Fès'),
            (137, 'G839409', '2029-06-05', '8 Boulevard Zerktouni, Casablanca'),
            (138, 'B283346', '2032-02-11', '136 Boulevard Zerktouni, Rabat'),
            (139, 'K141436', '2035-01-02', '169 Rue Oued Sebou, Marrakech'),
            (140, 'J328290', '2028-08-18', '170 Rue Oued Sebou, Agadir'),
            (141, 'D856852', '2036-06-09', '80 Rue Moulay Ismail, Agadir'),
            (142, 'D715056', '2028-03-30', '44 Rue Oued Sebou, Rabat'),
            (143, 'B549045', '2031-03-30', '166 Boulevard Hassan II, Agadir'),
            (144, 'F766812', '2030-08-08', '161 Boulevard Hassan II, Tanger'),
            (145, 'K356704', '2027-06-23', '21 Rue Ibn Sina, Oujda'),
            (146, 'A988976', '2031-06-22', '94 Rue Oued Sebou, Agadir'),
            (147, 'D580853', '2031-05-14', '171 Avenue des FAR, Casablanca'),
            (148, 'B705937', '2033-11-23', '68 Boulevard Zerktouni, Agadir'),
            (149, 'D702501', '2035-03-26', '2 Rue Ibn Sina, Tétouan'),
            (150, 'K788543', '2033-02-14', '51 Boulevard Hassan II, Marrakech'),
            (151, 'C146640', '2036-01-15', '64 Rue Moulay Ismail, Fès'),
            (152, 'D261877', '2030-09-09', '146 Rue Ibn Sina, Marrakech'),
            (153, 'C230667', '2036-08-02', '61 Rue Ibn Sina, Rabat'),
            (154, 'C564267', '2031-10-15', '54 Avenue Allal Ben Abdellah, Tanger'),
            (155, 'H138969', '2032-08-05', '58 Boulevard Hassan II, Fès'),
            (156, 'A118497', '2030-07-02', '161 Avenue Mohammed V, Tétouan'),
            (157, 'C936062', '2035-02-27', '84 Avenue des FAR, Casablanca'),
            (158, 'A663884', '2028-06-23', '41 Rue Oued Sebou, Marrakech'),
            (159, 'B136899', '2028-02-15', '70 Avenue Mohammed V, Casablanca'),
            (160, 'E401063', '2032-02-28', '102 Avenue Mohammed V, Agadir'),
            (161, 'E699320', '2032-02-21', '104 Boulevard Hassan II, Tanger'),
            (162, 'H529728', '2028-04-05', '64 Rue Moulay Ismail, Tanger'),
            (163, 'G377821', '2035-11-01', '59 Avenue des FAR, Fès'),
            (164, 'F777665', '2030-09-04', '7 Avenue Mohammed V, Marrakech'),
            (165, 'B184080', '2027-06-09', '8 Avenue des FAR, Rabat'),
            (166, 'A681146', '2027-10-21', '51 Rue Oued Sebou, Agadir'),
            (167, 'J301745', '2035-06-05', '87 Avenue Allal Ben Abdellah, Tanger'),
            (168, 'E442479', '2033-12-26', '54 Rue Oued Sebou, Rabat'),
            (169, 'J876574', '2036-03-07', '148 Avenue des FAR, Casablanca'),
            (170, 'H218629', '2028-08-27', '2 Rue Moulay Ismail, Rabat'),
            (171, 'F755650', '2036-04-25', '158 Rue Oued Sebou, Marrakech'),
            (172, 'C836109', '2029-08-03', '69 Avenue Annakhil, Casablanca'),
            (173, 'D581896', '2036-03-10', '81 Avenue Allal Ben Abdellah, Casablanca'),
            (174, 'J275737', '2032-07-21', '133 Rue Moulay Ismail, Tanger'),
            (175, 'D285120', '2028-02-27', '94 Rue Moulay Ismail, Rabat'),
            (176, 'H646139', '2033-11-26', '175 Boulevard Zerktouni, Kénitra'),
            (177, 'C556599', '2028-02-20', '96 Avenue Mohammed V, Tanger'),
            (178, 'H374508', '2036-08-06', '62 Boulevard Zerktouni, Agadir'),
            (179, 'K861425', '2028-09-19', '39 Rue Moulay Ismail, Tanger'),
            (180, 'H517488', '2032-10-02', '67 Avenue Allal Ben Abdellah, Oujda'),
            (181, 'A748309', '2036-04-04', '54 Rue Oued Sebou, Kénitra'),
            (182, 'J863825', '2036-06-16', '87 Rue Al Fourat, Marrakech'),
            (183, 'A793872', '2031-02-02', '6 Rue Al Fourat, Marrakech'),
            (184, 'F262278', '2036-08-26', '171 Rue Moulay Ismail, Rabat'),
            (185, 'A434413', '2031-03-06', '171 Rue Al Fourat, Casablanca'),
            (186, 'B490729', '2033-05-21', '111 Rue Oued Sebou, Meknès'),
            (187, 'A455660', '2033-12-10', '155 Rue Ibn Sina, Agadir'),
            (188, 'C499652', '2028-01-30', '2 Rue Oued Sebou, Fès'),
            (189, 'B828496', '2035-03-30', '27 Boulevard Hassan II, Tétouan'),
            (190, 'H699385', '2029-04-27', '44 Rue Ibn Sina, Fès'),
            (191, 'F960023', '2027-05-12', '94 Avenue Mohammed V, Marrakech'),
            (192, 'C380476', '2035-01-11', '138 Rue Ibn Sina, Fès'),
            (193, 'D423703', '2028-01-11', '113 Avenue Annakhil, Fès'),
            (194, 'C653196', '2032-11-29', '9 Avenue Annakhil, Marrakech'),
            (195, 'A999607', '2030-03-21', '75 Boulevard Zerktouni, Rabat'),
            (196, 'B977841', '2034-04-06', '98 Rue Al Fourat, Agadir'),
            (197, 'B472041', '2034-02-14', '90 Avenue des FAR, Oujda'),
            (198, 'H167722', '2035-12-14', '153 Rue Ibn Sina, Oujda'),
            (199, 'H818466', '2030-11-02', '110 Avenue Mohammed V, Marrakech'),
            (200, 'A953966', '2034-07-10', '179 Rue Oued Sebou, Marrakech'),
            (201, 'E646052', '2027-06-22', '52 Avenue Allal Ben Abdellah, Meknès'),
            (202, 'D589766', '2031-02-03', '7 Rue Moulay Ismail, Fès'),
            (203, 'K435065', '2035-04-02', '93 Rue Moulay Ismail, Oujda'),
            (204, 'G802692', '2034-08-21', '114 Avenue Allal Ben Abdellah, Tanger'),
            (205, 'J461133', '2036-12-11', '138 Boulevard Hassan II, Agadir'),
            (206, 'K821326', '2029-02-14', '45 Avenue des FAR, Casablanca'),
            (207, 'A887856', '2032-06-28', '40 Avenue Allal Ben Abdellah, Casablanca'),
            (208, 'G430763', '2031-06-26', '11 Avenue des FAR, Rabat'),
            (209, 'D806318', '2034-04-28', '143 Avenue Annakhil, Meknès'),
            (210, 'B341012', '2031-06-05', '154 Boulevard Zerktouni, Marrakech'),
            (211, 'K834820', '2033-01-23', '107 Avenue Allal Ben Abdellah, Casablanca'),
            (212, 'E602049', '2027-05-20', '151 Rue Moulay Ismail, Tanger'),
            (213, 'E457263', '2027-02-16', '82 Avenue Mohammed V, Fès'),
            (214, 'K454036', '2031-07-21', '164 Boulevard Hassan II, Fès'),
            (215, 'G760793', '2034-11-13', '179 Avenue Allal Ben Abdellah, Marrakech'),
            (216, 'C673758', '2035-10-24', '6 Rue Oued Sebou, Rabat'),
            (217, 'K165781', '2030-10-17', '6 Boulevard Zerktouni, Tétouan'),
            (218, 'D306196', '2028-02-17', '33 Rue Oued Sebou, Marrakech'),
            (219, 'E432039', '2035-10-21', '26 Rue Oued Sebou, Marrakech'),
            (220, 'J613296', '2032-03-26', '52 Rue Al Fourat, Marrakech'),
            (221, 'H954741', '2030-12-15', '130 Boulevard Zerktouni, Marrakech'),
            (222, 'A589736', '2029-04-01', '74 Rue Al Fourat, Tanger'),
            (223, 'B761440', '2027-10-03', '119 Boulevard Zerktouni, Rabat'),
            (224, 'G167077', '2029-10-22', '109 Boulevard Zerktouni, Rabat'),
            (225, 'B225478', '2032-11-06', '72 Boulevard Hassan II, Fès'),
            (226, 'B116147', '2030-10-13', '30 Rue Moulay Ismail, Rabat'),
            (227, 'B757111', '2029-10-25', '173 Rue Oued Sebou, Agadir'),
            (228, 'A838892', '2031-10-25', '172 Boulevard Hassan II, Tanger'),
            (229, 'A622889', '2028-04-10', '177 Avenue Mohammed V, Oujda'),
            (230, 'F944246', '2028-01-03', '132 Boulevard Hassan II, Marrakech'),
            (231, 'F710033', '2028-07-19', '66 Avenue Annakhil, Marrakech'),
            (232, 'D710001', '2034-03-28', '106 Boulevard Hassan II, Rabat'),
            (233, 'D960211', '2035-07-09', '93 Rue Al Fourat, Tanger'),
            (234, 'K798096', '2034-12-08', '31 Rue Oued Sebou, Agadir'),
            (235, 'K488237', '2027-01-02', '144 Avenue Mohammed V, Marrakech'),
            (236, 'F979614', '2027-07-08', '73 Boulevard Zerktouni, Fès'),
            (237, 'B574412', '2028-11-21', '123 Boulevard Hassan II, Rabat'),
            (238, 'J327061', '2035-03-14', '72 Avenue Annakhil, Rabat'),
            (239, 'K984829', '2028-11-01', '66 Boulevard Zerktouni, Agadir'),
            (240, 'H527406', '2036-02-09', '8 Rue Ibn Sina, Fès'),
            (241, 'F403621', '2030-07-30', '32 Rue Al Fourat, Agadir'),
            (242, 'J575018', '2035-10-26', '104 Rue Oued Sebou, Casablanca'),
            (243, 'H409150', '2029-12-28', '108 Avenue Annakhil, Tétouan'),
            (244, 'B754048', '2030-01-28', '14 Avenue Annakhil, Casablanca'),
            (245, 'C731775', '2031-11-16', '79 Rue Al Fourat, Fès'),
            (246, 'C223887', '2031-08-10', '27 Boulevard Hassan II, Meknès'),
            (247, 'K859123', '2032-08-07', '111 Boulevard Zerktouni, Casablanca'),
            (248, 'A573149', '2029-10-12', '22 Rue Moulay Ismail, Tanger'),
            (249, 'E699314', '2028-11-03', '10 Rue Moulay Ismail, Meknès'),
            (250, 'E335075', '2032-10-18', '105 Avenue Allal Ben Abdellah, Kénitra'),
            (251, 'J532054', '2031-03-21', '39 Avenue Annakhil, Marrakech'),
            (252, 'F281057', '2034-11-12', '165 Rue Ibn Sina, Marrakech'),
            (253, 'J429329', '2028-01-30', '102 Avenue des FAR, Rabat'),
            (254, 'H566178', '2036-07-04', '135 Rue Al Fourat, Rabat'),
            (255, 'B583381', '2028-02-07', '140 Avenue Annakhil, Marrakech'),
            (256, 'C514655', '2034-08-22', '18 Boulevard Hassan II, Marrakech'),
            (257, 'E197342', '2027-10-27', '144 Boulevard Hassan II, Casablanca'),
            (258, 'A291077', '2036-03-05', '157 Rue Oued Sebou, Meknès'),
            (259, 'G199424', '2036-03-08', '24 Boulevard Hassan II, Tanger'),
            (260, 'G267572', '2035-10-26', '137 Rue Oued Sebou, Meknès'),
            (261, 'G502145', '2034-04-06', '30 Rue Ibn Sina, Meknès'),
            (262, 'H239706', '2032-03-24', '94 Rue Al Fourat, Rabat'),
            (263, 'A653963', '2029-08-27', '111 Rue Moulay Ismail, Agadir'),
            (264, 'F707074', '2030-10-19', '107 Rue Oued Sebou, Fès'),
            (265, 'C153674', '2029-06-09', '40 Rue Al Fourat, Agadir'),
            (266, 'C598033', '2028-07-22', '49 Avenue des FAR, Rabat'),
            (267, 'J321515', '2028-06-29', '146 Avenue Mohammed V, Casablanca'),
            (268, 'G455231', '2034-05-08', '10 Rue Moulay Ismail, Tanger'),
            (269, 'F285328', '2030-11-28', '119 Avenue des FAR, Casablanca'),
            (270, 'C694428', '2028-09-02', '63 Rue Oued Sebou, Meknès'),
            (271, 'G429249', '2030-03-31', '29 Rue Moulay Ismail, Casablanca'),
            (272, 'C195593', '2031-12-15', '119 Avenue Allal Ben Abdellah, Rabat'),
            (273, 'A397210', '2035-11-10', '85 Avenue des FAR, Tanger'),
            (274, 'H626625', '2029-12-06', '18 Avenue Allal Ben Abdellah, Casablanca'),
            (275, 'A235412', '2028-10-18', '56 Avenue Annakhil, Fès'),
            (276, 'E703041', '2030-11-07', '39 Rue Moulay Ismail, Casablanca'),
            (277, 'J196457', '2028-08-19', '105 Rue Ibn Sina, Marrakech'),
            (278, 'G898885', '2029-04-18', '101 Rue Moulay Ismail, Fès'),
            (279, 'J644154', '2030-11-14', '92 Rue Oued Sebou, Casablanca'),
            (280, 'A893170', '2033-03-30', '74 Avenue Allal Ben Abdellah, Agadir'),
            (281, 'D545053', '2035-02-15', '85 Avenue Mohammed V, Marrakech'),
            (282, 'K723250', '2034-06-17', '75 Rue Oued Sebou, Tanger'),
            (283, 'G606395', '2033-09-01', '78 Rue Al Fourat, Tétouan'),
            (284, 'E331095', '2027-09-20', '152 Rue Al Fourat, Fès'),
            (285, 'F233838', '2034-01-19', '166 Boulevard Zerktouni, Rabat'),
            (286, 'H865254', '2033-02-28', '27 Avenue Mohammed V, Marrakech'),
            (287, 'H538178', '2033-08-28', '81 Rue Ibn Sina, Casablanca'),
            (288, 'H234994', '2028-07-25', '11 Avenue Mohammed V, Agadir'),
            (289, 'K500156', '2031-04-25', '5 Rue Oued Sebou, Marrakech'),
            (290, 'J258174', '2029-08-10', '103 Boulevard Zerktouni, Oujda'),
            (291, 'K563230', '2030-06-29', '133 Rue Al Fourat, Casablanca'),
            (292, 'G967795', '2035-03-09', '106 Avenue Annakhil, Casablanca'),
            (293, 'J239060', '2028-12-02', '68 Boulevard Hassan II, Rabat'),
            (294, 'D776694', '2027-02-06', '55 Rue Oued Sebou, Casablanca'),
            (295, 'F607753', '2027-03-28', '92 Rue Ibn Sina, Marrakech'),
            (296, 'C300468', '2031-04-01', '148 Avenue Allal Ben Abdellah, Marrakech'),
            (297, 'H777043', '2030-12-12', '140 Rue Ibn Sina, Casablanca'),
            (298, 'A424376', '2036-10-27', '51 Rue Oued Sebou, Casablanca'),
            (299, 'J206166', '2035-12-11', '179 Rue Moulay Ismail, Fès'),
            (300, 'H827576', '2031-06-26', '25 Avenue Allal Ben Abdellah, Tanger'),
            (301, 'C671596', '2033-04-18', '60 Boulevard Zerktouni, Fès'),
            (302, 'E409635', '2029-02-11', '92 Rue Ibn Sina, Tanger'),
            (303, 'K720443', '2036-07-05', '102 Boulevard Hassan II, Oujda'),
            (304, 'G634893', '2032-03-21', '152 Rue Ibn Sina, Marrakech'),
            (305, 'D298040', '2028-10-22', '5 Avenue Mohammed V, Marrakech');
        INSERT INTO customer_profiles (user_id, driving_licence_no, licence_expiry_date, address)
        SELECT u.user_id, p.driving_licence_no, p.licence_expiry_date, p.address
        FROM autoloc_demo_profiles p JOIN autoloc_demo_user_ids u ON u.seed_id = p.user_id;
        DROP TEMPORARY TABLE autoloc_demo_profiles;

        -- 2. Vehicle categories (ids 1 to 5)
        INSERT INTO vehicle_categories (id, name, description) VALUES
            (1, 'Berline Prestige', 'Grandes berlines haut de gamme, confort et élégance'),
            (2, 'Berline Premium', 'Berlines premium et électriques pour la ville'),
            (3, 'Sport & Grand Tourisme', 'Coupés sportifs et voitures de grand tourisme'),
            (4, 'SUV Prestige', 'SUV haut de gamme pour voyager avec confort'),
            (5, 'Van & Aventure Premium', 'Vans de luxe et 4x4 premium spacieux');
        -- 3. Optional equipment, price per day in MAD (ids 1 to 3)
        INSERT INTO equipment (id, name, description, daily_price) VALUES
            (1, 'GPS', 'Navigation GPS avec cartes du Maroc', 40.00),
            (2, 'Siège enfant', 'Siège auto homologué pour enfant', 30.00),
            (3, 'Conducteur supplémentaire', 'Ajout d''un second conducteur au contrat', 50.00);
        -- 8. Fleet: 60 premium vehicles (ids 1 to 60). All AVAILABLE except 2 under MAINTENANCE;
        --    no vehicle is RENTED because rentals are seeded by a later ticket.
        INSERT INTO vehicles (id, category_id, brand, model, licence_plate, fuel_type, gearbox, seats, daily_rate, current_mileage, status, created_at, updated_at) VALUES
            (1, 1, 'Mercedes-Benz', 'S-Class', '56763-B-40', 'HYBRID', 'AUTOMATIC', 5, 3400.00, 88300, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (2, 1, 'Mercedes-Benz', 'S-Class', '82266-B-6', 'HYBRID', 'AUTOMATIC', 5, 3500.00, 71750, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (3, 1, 'Mercedes-Benz', 'S-Class', '78134-D-57', 'HYBRID', 'AUTOMATIC', 5, 3300.00, 94900, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (4, 1, 'Mercedes-Benz', 'S-Class', '47412-B-57', 'HYBRID', 'AUTOMATIC', 5, 3400.00, 52050, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (5, 1, 'BMW', '7 Series', '57566-E-1', 'HYBRID', 'AUTOMATIC', 5, 3300.00, 76850, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (6, 1, 'BMW', '7 Series', '87026-E-57', 'HYBRID', 'AUTOMATIC', 5, 3100.00, 59900, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (7, 1, 'BMW', '7 Series', '37737-E-6', 'HYBRID', 'AUTOMATIC', 5, 3200.00, 40600, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (8, 1, 'BMW', '7 Series', '99044-A-6', 'HYBRID', 'AUTOMATIC', 5, 3300.00, 86600, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (9, 1, 'Audi', 'A8', '80361-D-47', 'PETROL', 'AUTOMATIC', 5, 2900.00, 106900, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (10, 1, 'Audi', 'A8', '16018-D-6', 'PETROL', 'AUTOMATIC', 5, 3000.00, 23650, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (11, 1, 'Audi', 'A8', '81675-H-26', 'PETROL', 'AUTOMATIC', 5, 3100.00, 32200, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (12, 1, 'Audi', 'A8', '58735-D-47', 'PETROL', 'AUTOMATIC', 5, 2900.00, 116350, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (13, 1, 'Porsche', 'Panamera', '79585-D-6', 'HYBRID', 'AUTOMATIC', 5, 3600.00, 36000, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (14, 1, 'Porsche', 'Panamera', '90952-B-47', 'HYBRID', 'AUTOMATIC', 5, 3700.00, 113050, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (15, 1, 'Porsche', 'Panamera', '59440-H-57', 'HYBRID', 'AUTOMATIC', 5, 3500.00, 36750, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (16, 1, 'Porsche', 'Panamera', '16874-H-26', 'HYBRID', 'AUTOMATIC', 5, 3600.00, 29200, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (17, 2, 'Mercedes-Benz', 'E-Class', '68161-H-1', 'HYBRID', 'AUTOMATIC', 5, 2600.00, 22250, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (18, 2, 'Mercedes-Benz', 'E-Class', '73668-D-57', 'HYBRID', 'AUTOMATIC', 5, 2400.00, 101150, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (19, 2, 'Mercedes-Benz', 'E-Class', '63903-B-1', 'HYBRID', 'AUTOMATIC', 5, 2500.00, 25000, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (20, 2, 'Mercedes-Benz', 'E-Class', '65063-A-6', 'HYBRID', 'AUTOMATIC', 5, 2600.00, 61750, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (21, 2, 'BMW', '5 Series', '99634-H-47', 'HYBRID', 'AUTOMATIC', 5, 2300.00, 52750, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (22, 2, 'BMW', '5 Series', '54415-D-57', 'HYBRID', 'AUTOMATIC', 5, 2400.00, 86200, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (23, 2, 'BMW', '5 Series', '14165-D-26', 'HYBRID', 'AUTOMATIC', 5, 2500.00, 39050, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (24, 2, 'BMW', '5 Series', '75824-E-26', 'HYBRID', 'AUTOMATIC', 5, 2300.00, 74200, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (25, 2, 'Audi', 'A6', '38799-W-47', 'HYBRID', 'AUTOMATIC', 5, 2300.00, 35150, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (26, 2, 'Audi', 'A6', '64065-W-57', 'HYBRID', 'AUTOMATIC', 5, 2400.00, 28450, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (27, 2, 'Audi', 'A6', '78623-H-33', 'HYBRID', 'AUTOMATIC', 5, 2200.00, 75800, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (28, 2, 'Audi', 'A6', '87625-W-26', 'HYBRID', 'AUTOMATIC', 5, 2300.00, 69400, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (29, 2, 'Tesla', 'Model S', '20024-B-26', 'ELECTRIC', 'AUTOMATIC', 5, 2900.00, 101400, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (30, 2, 'Tesla', 'Model S', '83736-B-33', 'ELECTRIC', 'AUTOMATIC', 5, 2700.00, 71200, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (31, 2, 'Tesla', 'Model S', '62522-W-47', 'ELECTRIC', 'AUTOMATIC', 5, 2800.00, 55900, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (32, 2, 'Tesla', 'Model S', '16345-A-33', 'ELECTRIC', 'AUTOMATIC', 5, 2900.00, 119400, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (33, 3, 'Porsche', '911', '70908-B-47', 'PETROL', 'AUTOMATIC', 4, 4100.00, 32150, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (34, 3, 'Porsche', '911', '50777-H-26', 'PETROL', 'AUTOMATIC', 4, 4200.00, 96100, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (35, 3, 'Porsche', '911', '79219-A-47', 'PETROL', 'AUTOMATIC', 4, 4300.00, 87900, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (36, 3, 'Porsche', '911', '28006-A-33', 'PETROL', 'AUTOMATIC', 4, 4100.00, 25050, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (37, 3, 'Maserati', 'GranTurismo', '90828-E-1', 'PETROL', 'AUTOMATIC', 4, 4000.00, 23350, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (38, 3, 'Maserati', 'GranTurismo', '11674-D-47', 'PETROL', 'AUTOMATIC', 4, 4100.00, 13200, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (39, 3, 'Maserati', 'GranTurismo', '84606-A-1', 'PETROL', 'AUTOMATIC', 4, 3900.00, 63500, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (40, 3, 'Maserati', 'GranTurismo', '26018-D-47', 'PETROL', 'AUTOMATIC', 4, 4000.00, 74700, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (41, 3, 'Jaguar', 'F-Type', '13728-W-40', 'PETROL', 'AUTOMATIC', 2, 3900.00, 57850, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (42, 3, 'Jaguar', 'F-Type', '21603-A-40', 'PETROL', 'AUTOMATIC', 2, 3700.00, 66350, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (43, 3, 'Jaguar', 'F-Type', '16398-D-33', 'PETROL', 'AUTOMATIC', 2, 3800.00, 71400, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (44, 3, 'Jaguar', 'F-Type', '47254-W-40', 'PETROL', 'AUTOMATIC', 2, 3900.00, 68450, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (45, 4, 'Land Rover', 'Range Rover Sport', '73660-A-40', 'HYBRID', 'AUTOMATIC', 5, 3400.00, 11950, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (46, 4, 'Land Rover', 'Range Rover Sport', '62112-E-57', 'HYBRID', 'AUTOMATIC', 5, 3500.00, 63200, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (47, 4, 'Land Rover', 'Range Rover Sport', '24179-H-26', 'HYBRID', 'AUTOMATIC', 5, 3600.00, 54300, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (48, 4, 'Land Rover', 'Range Rover Sport', '22648-D-26', 'HYBRID', 'AUTOMATIC', 5, 3400.00, 58600, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (49, 4, 'Porsche', 'Cayenne', '30010-D-26', 'HYBRID', 'AUTOMATIC', 5, 3300.00, 9500, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (50, 4, 'Porsche', 'Cayenne', '92369-B-1', 'HYBRID', 'AUTOMATIC', 5, 3400.00, 24600, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (51, 4, 'Porsche', 'Cayenne', '93434-D-1', 'HYBRID', 'AUTOMATIC', 5, 3200.00, 104150, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (52, 4, 'Porsche', 'Cayenne', '45884-D-40', 'HYBRID', 'AUTOMATIC', 5, 3300.00, 73250, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (53, 4, 'Mercedes-Benz', 'GLE', '11090-D-6', 'HYBRID', 'AUTOMATIC', 5, 3200.00, 39800, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (54, 4, 'Mercedes-Benz', 'GLE', '65162-H-33', 'HYBRID', 'AUTOMATIC', 5, 3000.00, 63400, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (55, 5, 'Mercedes-Benz', 'V-Class', '19867-W-1', 'DIESEL', 'AUTOMATIC', 7, 2900.00, 10950, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (56, 5, 'Mercedes-Benz', 'V-Class', '24145-W-57', 'DIESEL', 'AUTOMATIC', 7, 3000.00, 72500, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (57, 5, 'Mercedes-Benz', 'V-Class', '79901-H-33', 'DIESEL', 'AUTOMATIC', 7, 2800.00, 105800, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (58, 5, 'Land Rover', 'Defender 110', '59254-D-1', 'DIESEL', 'AUTOMATIC', 7, 3200.00, 110900, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (59, 5, 'Land Rover', 'Defender 110', '72176-A-40', 'DIESEL', 'AUTOMATIC', 7, 3300.00, 89850, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00'),
            (60, 5, 'Land Rover', 'Defender 110', '21601-W-33', 'DIESEL', 'AUTOMATIC', 7, 3100.00, 61050, 'AVAILABLE', '2024-09-02 09:00:00', '2024-09-02 09:00:00');
        -- 9. Two vehicles under maintenance, each with its current maintenance record
        UPDATE vehicles SET status = 'MAINTENANCE' WHERE id IN (34, 57);
        SELECT user_id INTO agent FROM autoloc_demo_user_ids WHERE seed_id = 2;
        INSERT INTO maintenance_records (vehicle_id, performed_on, maintenance_type, cost, mileage, notes, recorded_by_id) VALUES
            (34, '2026-11-10', 'Vidange et filtres', 650.00, 96100, 'Véhicule immobilisé pour entretien', agent),
            (57, '2026-11-10', 'Remplacement des plaquettes de frein', 1200.00, 105800, 'Véhicule immobilisé pour entretien', agent);
    END IF;

    SET current_monday = DATE_SUB(CURRENT_DATE(), INTERVAL WEEKDAY(CURRENT_DATE()) DAY);
    SELECT vat_rate_pct, late_fee_rate_pct, currency_code INTO vat_rate, late_rate, currency
    FROM app_settings WHERE id = 1;

    -- Generate completed rentals and matching invoices for 106 full weeks.
    WHILE week_index < 106 DO
        SET week_start = DATE_ADD(DATE_SUB(current_monday, INTERVAL 106 WEEK), INTERVAL week_index WEEK);
        SET category = 1;
        WHILE category <= 5 DO
            -- Economy and city cars have steady demand. SUV demand peaks in summer
            -- and utility demand rises near year-end.
            SET weekly_count = CASE category
                WHEN 1 THEN 3 + MOD(week_index, 2)
                WHEN 2 THEN 3 + MOD(week_index + 1, 3)
                WHEN 3 THEN 2 + MOD(week_index, 3)
                WHEN 4 THEN 2 + IF(MONTH(week_start) BETWEEN 6 AND 8, 4, 0) + MOD(week_index, 2)
                ELSE 2 + IF(MONTH(week_start) IN (11, 12), 2, 0)
            END;
            SELECT COUNT(*) INTO fleet_size FROM vehicles
            WHERE id BETWEEN 1 AND 60 AND category_id = category AND status = 'AVAILABLE' AND is_active = TRUE;
            IF fleet_size < weekly_count THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Demo fleet has too few available vehicles';
            END IF;
            SET slot = 0;
            WHILE slot < weekly_count DO
                SET vehicle_offset = MOD(week_index + slot, fleet_size);
                SELECT v.id, v.daily_rate, v.current_mileage INTO vehicle, daily_rate, mileage
                FROM vehicles v WHERE v.id BETWEEN 1 AND 60 AND v.category_id = category AND v.status = 'AVAILABLE' AND v.is_active = TRUE
                ORDER BY v.id LIMIT vehicle_offset, 1;

                -- Economy/city groups reuse frequent customers. Other groups draw
                -- from the wider customer base. Most departures fall Thursday–Saturday.
                SET seed_customer = 6 + IF(category <= 2, MOD(week_index * 11 + slot * 7 + category, 75),
                    75 + MOD(week_index * 23 + slot * 13 + category, 225));
                SET seed_agent = 2 + MOD(week_index + slot + category, 3);
                SELECT user_id INTO customer FROM autoloc_demo_user_ids WHERE seed_id = seed_customer;
                SELECT user_id INTO agent FROM autoloc_demo_user_ids WHERE seed_id = seed_agent;
                SET day_offset = IF(MOD(week_index + slot + category, 4) = 0, MOD(slot + week_index, 3),
                    3 + MOD(slot + category, 3));
                SET late_days = IF(day_offset < 5 AND MOD(week_index * 7 + slot * 5 + category * 3, 17) = 0, 1, 0);
                SET rental_days = LEAST(1 + MOD(week_index + slot + category, 4), 6 - day_offset - late_days);
                SET pickup_day = DATE_ADD(week_start, INTERVAL day_offset DAY);
                SET planned_return = DATE_ADD(pickup_day, INTERVAL rental_days DAY);
                SET actual_return = DATE_ADD(planned_return, INTERVAL late_days DAY);
                SET return_time = TIMESTAMP(actual_return, '17:00:00');

                INSERT INTO reservations (customer_id, vehicle_id, pickup_date, planned_return_date,
                    vehicle_daily_rate, status, created_at)
                VALUES (customer, vehicle, pickup_day, planned_return, daily_rate, 'COMPLETED',
                    TIMESTAMP(DATE_SUB(pickup_day, INTERVAL 5 DAY), '10:00:00'));
                SET reservation = LAST_INSERT_ID();

                SET extras = 0;
                IF MOD(week_index + slot, 3) = 0 OR (category = 4 AND MOD(slot, 2) = 0) THEN
                    SET item = IF(category = 4, 1, 1 + MOD(week_index + slot + category, 3));
                    SELECT daily_price INTO equipment_price FROM equipment WHERE id = item;
                    INSERT INTO reservation_equipment (reservation_id, equipment_id, quantity, booked_daily_price)
                    VALUES (reservation, item, 1, equipment_price);
                    SET extras = equipment_price * rental_days;
                END IF;

                -- Mileages grow chronologically and finish below the current demo odometer.
                SET mileage = GREATEST(0, mileage - (106 - week_index) * 300);
                INSERT INTO rentals (reservation_id, category_id_snapshot, pickup_agent_id, return_agent_id,
                    pickup_at, returned_at, pickup_mileage, return_mileage, pickup_fuel_pct, return_fuel_pct, status, created_at)
                VALUES (reservation, category, agent, agent, TIMESTAMP(pickup_day, '09:00:00'), return_time,
                    mileage, mileage + 40 + MOD(week_index * 11 + slot * 17, 180), 100, 55 + MOD(slot * 13, 46),
                    'RETURNED', TIMESTAMP(pickup_day, '09:00:00'));
                SET rental = LAST_INSERT_ID();

                SET rental_total = rental_days * daily_rate;
                SET late_fee = ROUND(late_days * daily_rate * late_rate / 100, 2);
                SET subtotal = rental_total + extras + late_fee;
                SET vat = ROUND(subtotal * vat_rate / 100, 2);
                INSERT INTO invoices (rental_id, invoice_number, issued_at, planned_rental_days, late_days,
                    vehicle_daily_rate, rental_amount, equipment_amount, late_fee_rate_pct, late_fee_amount,
                    subtotal, vat_rate_pct, vat_amount, total_amount, currency_code)
                VALUES (rental, CONCAT('AUTOLOC-DEMO-', rental), return_time, rental_days, late_days, daily_rate,
                    rental_total, extras, late_rate, late_fee, subtotal, vat_rate, vat, subtotal + vat, currency);

                SET slot = slot + 1;
            END WHILE;
            SET category = category + 1;
        END WHILE;
        SET week_index = week_index + 1;
    END WHILE;
    DROP TEMPORARY TABLE autoloc_demo_user_ids, autoloc_demo_users;
    COMMIT;
    SELECT 'AutoLoc demo data installed.' AS seed_status;
END//
DELIMITER ;

CALL autoloc_apply_demo_seed();
DROP PROCEDURE autoloc_apply_demo_seed;
