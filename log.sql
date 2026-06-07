-- Keep a log of any SQL queries you execute as you solve the mystery.

-- Trying to find the details of the mystery
SELECT id, description FROM crime_scene_reports
WHERE year = 2024
AND month = 7
AND day = 28
AND street = 'Humphrey Street';
-- 3 witnesses, 10:15 am, bakery

-- Trying to find the interviews to get clues
SELECT id, name, transcript FROM interviews
WHERE year = 2024
AND month = 7
AND day = 28;
-- Sometime within ten minutes of the theft, car in the bakery.
-- Earlier this morning the ATM on Leggett Street and saw the thief there withdrawing some money.
-- called someone who talked to them for less than a minute, planning to take the earliest flight out of Fiftyville tomorrow, accomplice involved

-- Trying to find out license number
SELECT id, minute, activity, license_plate FROM bakery_security_logs
WHERE year = 2024
AND month = 7
AND day = 28
AND hour = 10;
--  260 | 16     | exit     | 5P2BI95       |
--| 261 | 18     | exit     | 94KL13X       |
--| 262 | 18     | exit     | 6P58WS2       |
--| 263 | 19     | exit     | 4328GD8       |
--| 264 | 20     | exit     | G412CB7       |
--| 265 | 21     | exit     | L93JTIZ       |
--| 266 | 23     | exit     | 322W7JE       |
--| 267 | 23     | exit     | 0NTHK55

--Trying to find out account number
SELECT id, account_number, amount FROM atm_transactions
WHERE year = 2024
AND month = 7
AND day = 28
AND atm_location = 'Leggett Street'
AND transaction_type = 'withdraw';
--  246 | 28500762 | 48     |
--| 264 | 28296815 | 20     |
--| 266 | 76054385 | 60     |
--| 267 | 49610011 | 50     |
--| 269 | 16153065 | 80
--  288 | 25506511   20     |
--| 313 | 81061156 | 30     |
--| 336 | 26013199 | 35

-- Trying to find out person id
SELECT person_id FROM bank_accounts
WHERE account_number IN(
    SELECT account_number FROM atm_transactions
    WHERE year = 2024
    AND month = 7
    AND day = 28
    AND atm_location = 'Leggett Street'
    AND transaction_type = 'withdraw'
);
--  686048    |
--| 514354    |
--| 458378    |
--| 395717    |
--| 396669    |
--| 467400    |
--| 449774    |
--| 438727

-- Trying to find out caller and receiver numbers
SELECT id, caller, receiver, duration FROM phone_calls
WHERE year = 2024
AND month = 7
AND day = 28
AND duration < 60;
-- | 221 | (130) 555-0289 | (996) 555-8899 | 51       |
-- | 224 | (499) 555-9472 | (892) 555-8872 | 36       |
-- | 233 | (367) 555-5533 | (375) 555-8161 | 45       |
-- | 251 | (499) 555-9472 | (717) 555-1342 | 50       |
-- | 254 | (286) 555-6063 | (676) 555-6554 | 43       |
-- | 255 | (770) 555-1861 | (725) 555-3243 | 49       |
-- | 261 | (031) 555-6622 | (910) 555-3251 | 38       |
-- | 279 | (826) 555-1652 | (066) 555-9701 | 55       |
-- | 281 | (338) 555-6650 | (704) 555-2131 | 54       |

-- Trying to find out details of suspects
SELECT * FROM people
WHERE phone_number IN (
    SELECT caller FROM phone_calls
    WHERE year = 2024
    AND month = 7
    AND day = 28
    AND duration < 60
)
AND license_plate IN (
    SELECT license_plate FROM bakery_security_logs
    WHERE year = 2024
    AND month = 7
    AND day = 28
    AND hour = 10
    AND minute >= 15
    AND minute <= 25
);
--|   id   |  name  |  phone_number  | passport_number | license_plate |
--| 398010 | Sofia  | (130) 555-0289 | 1695452385      | G412CB7       |
--| 514354 | Diana  | (770) 555-1861 | 3592750733      | 322W7JE       |
--| 560886 | Kelsey | (499) 555-9472 | 8294398571      | 0NTHK55       |
--| 686048 | Bruce  | (367) 555-5533 | 5773159633      | 94KL13X       |

-- Trying to find the id of Fiftyville airport
SELECT id FROM airports
WHERE city = 'Fiftyville';
-- Fiftyville id 8

-- Trying to find the first flight the next day out of Fiftyville
SELECT id, destination_airport_id, hour, minute FROM flights
WHERE origin_airport_id = 8
AND year = 2024
AND month = 7
AND day = 29
ORDER BY hour, minute;
-- First flight is at 8 20, id 36, destn_id 4

-- Trying to find out the passport numbers of the suspects
SELECT passport_number FROM passengers
WHERE flight_id = 36
AND passport_number IN (
    SELECT passport_number FROM people
    WHERE phone_number IN (
        SELECT caller FROM phone_calls
        WHERE year = 2024
        AND month = 7
        AND day = 28
        AND duration < 60
    )
    AND license_plate IN (
        SELECT license_plate FROM bakery_security_logs
        WHERE year = 2024
        AND month = 7
        AND day = 28
        AND hour = 10
        AND minute >= 15
        AND minute <= 25
    )
);
-- | passport_number |
-- | 1695452385      |
-- | 5773159633      |
-- | 8294398571

-- Trying to find the destination
SELECT city FROM airports
WHERE id = 4;
-- New York City is the destination with id 4

-- Trying to find the name of the thief
SELECT name FROM people
WHERE passport_number In (
    SELECT passport_number FROM passengers
    WHERE flight_id = 36
    AND passport_number IN (
        SELECT passport_number FROM people
        WHERE phone_number IN (
            SELECT caller FROM phone_calls
            WHERE year = 2024
            AND month = 7
            AND day = 28
            AND duration < 60
        )
        AND license_plate IN (
            SELECT license_plate FROM bakery_security_logs
            WHERE year = 2024
            AND month = 7
            AND day = 28
            AND hour = 10
            AND minute >= 15
            AND minute <= 25
        )
    )
)
AND id IN (
    SELECT person_id FROM bank_accounts
    WHERE account_number IN(
        SELECT account_number FROM atm_transactions
        WHERE year = 2024
        AND month = 7
        AND day = 28
        AND atm_location = 'Leggett Street'
        AND transaction_type = 'withdraw'
    )
);
-- Bruce is the thief satisfying all the given clues

-- Trying to find the accomplice
SELECT name FROM people
WHERE phone_number = (
    SELECT receiver FROM phone_calls
    WHERE year = 2024
    AND month = 7
    AND day = 28
    AND duration < 60
    AND caller = (
        SELECT phone_number FROM people
        WHERE name = 'Bruce'
    )
);
-- Robin is his accomplice
