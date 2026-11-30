-- STEP 4 of 4: business queries and data changes for Report 2 Section IV.
-- Run shelterclinic_schema.sql, capacity-trigger.sql and sample-data.sql first.
-- Run one query at a time in Workbench (put the cursor on it and press Cmd/Ctrl + Enter).
USE shelterclinic_schema;


-- =====================================================================
-- Q1 (JOIN + filter)
-- Question: Which animals are tagged "friendly", and what species are they?
-- =====================================================================
SELECT a.animal_id, a.name, a.species, t.tag_name
FROM animal AS a
JOIN animal_tag AS t ON t.animal_id = a.animal_id
WHERE t.tag_name = "friendly";


-- =====================================================================
-- Q2 (GROUP BY with COUNT and AVG)
-- Question: How many cats and dogs are in the shelter, and how old are they on average?
-- =====================================================================
SELECT species,
       COUNT(*) AS number_of_animals,
       ROUND(AVG(age), 1) AS average_age
FROM animal
GROUP BY species;


-- =====================================================================
-- Q3 (JOIN + GROUP BY + HAVING)
-- Question: Which animals have 2 or more tags (the best described animals for matching)?
-- =====================================================================
SELECT a.animal_id, a.name, COUNT(t.tag_name) AS number_of_tags
FROM animal AS a
JOIN animal_tag AS t ON t.animal_id = a.animal_id
GROUP BY a.animal_id, a.name
HAVING COUNT(t.tag_name) >= 2
ORDER BY number_of_tags DESC;


-- =====================================================================
-- Q4 (LEFT JOIN + GROUP BY)
-- Question: How many medical conditions does each animal have (including animals with none)?
-- =====================================================================
SELECT a.animal_id, a.name, COUNT(c.description) AS number_of_conditions
FROM animal AS a
LEFT JOIN medical_conditions AS c ON c.animal_id = a.animal_id
GROUP BY a.animal_id, a.name
ORDER BY number_of_conditions DESC, a.animal_id;


-- =====================================================================
-- Q5 (nested queries)
-- Question: Which animals have a medical condition but are still not vaccinated?
-- =====================================================================
SELECT animal_id, name, species
FROM animal
WHERE animal_id IN (SELECT animal_id FROM medical_conditions)
  AND animal_id IN (SELECT animal_id FROM medical_record WHERE is_vaccinated <> "YES");


-- =====================================================================
-- Q6 (nested query in SELECT) - the same check the capacity trigger uses
-- Question: How many open spots does the shelter have left?
-- =====================================================================
SELECT name,
       capacity,
       (SELECT COUNT(*) FROM animal) AS animals_in_shelter,
       capacity - (SELECT COUNT(*) FROM animal) AS open_spots
FROM shelter;


-- =====================================================================
-- Q7 (three-table JOIN + GROUP BY) - full medical history for each animal
-- Question: What is each animal's complete medical history in one row?
-- =====================================================================
SELECT a.animal_id,
       a.name,
       r.is_fixed,
       r.is_vaccinated,
       COALESCE(GROUP_CONCAT(c.description ORDER BY c.description SEPARATOR ", "), "None") AS conditions
FROM animal AS a
JOIN medical_record AS r ON r.animal_id = a.animal_id
LEFT JOIN medical_conditions AS c ON c.animal_id = a.animal_id
GROUP BY a.animal_id, a.name, r.is_fixed, r.is_vaccinated;


-- =====================================================================
-- INSERT with before and after
-- Task: A new adopter creates an account.
-- =====================================================================
SELECT * FROM user WHERE email = "lena.brooks@gmail.com";   -- before: no rows

INSERT INTO user (email, password) VALUES ("lena.brooks@gmail.com", "Lena#Adopts2026");

SELECT * FROM user WHERE email = "lena.brooks@gmail.com";   -- after: one new row


-- =====================================================================
-- UPDATE with before and after
-- Task: Mewton (animal 7) got his vaccines.
-- =====================================================================
SELECT * FROM medical_record WHERE animal_id = 7;   -- before: is_vaccinated = NO

UPDATE medical_record SET is_vaccinated = "YES" WHERE animal_id = 7;

SELECT * FROM medical_record WHERE animal_id = 7;   -- after: is_vaccinated = YES


-- =====================================================================
-- DELETE with before and after
-- Task: The shelter stops using the "noisy" tag.
-- ON DELETE CASCADE also removes it from every animal that had it.
-- =====================================================================
SELECT * FROM animal_tag WHERE tag_name = "noisy";   -- before: on animal 6

DELETE FROM Tag WHERE tag_name = "noisy";

SELECT * FROM animal_tag WHERE tag_name = "noisy";   -- after: no rows (cascade worked)


-- =====================================================================
-- Statements that SHOULD FAIL (screenshot the error in the Action Output panel)
-- =====================================================================

-- F1: UNIQUE email. Business rule: each email can only have one account.
-- Error 1062: Duplicate entry 'jordan.miller@gmail.com' for key 'user.email'
INSERT INTO user (email, password) VALUES ("jordan.miller@gmail.com", "Another#Pass123");

-- F2: CHECK chk_descr_length. Business rule: every animal needs a real description.
-- Error 3819: Check constraint 'chk_descr_length' is violated.
INSERT INTO animal (name, description, age, species) VALUES ("Biscuit", "Cute dog", 3, "DOG");

-- F3: singleton UNIQUE. Business rule: only one shelter can exist.
-- Error 1062: Duplicate entry '1' for key 'shelter.uq_shelter_singleton'
INSERT INTO shelter (shelter_id, name, capacity, password) VALUES (111111, "Second Shelter", 50, "Second#Shelter1");

-- F4: FOREIGN KEY. Business rule: a tag can only be attached to an animal that exists.
-- Error 1452: Cannot add or update a child row: a foreign key constraint fails
INSERT INTO animal_tag (animal_id, tag_name) VALUES (999, "calm");

-- F5: capacity trigger. Business rule: admissions are rejected when the shelter is full.
-- Shrink the capacity to the current number of animals, try to admit one more, then put it back.
UPDATE shelter SET capacity = (SELECT COUNT(*) FROM animal) WHERE shelter_id = 482913;
-- Error 1644: The shelter is at full capacity, so no more animals can be admitted.
INSERT INTO animal (name, description, age, species) VALUES ("Pepper", "Pepper is a shy cat found under a porch.", 3, "CAT");
UPDATE shelter SET capacity = 120 WHERE shelter_id = 482913;   -- set it back
