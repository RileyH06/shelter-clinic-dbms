-- STEP 2 of 4: business rule trigger. Run after shelterclinic_schema.sql.
-- Business rule: "Any valid admissions attempted when at capacity will be rejected."
-- Before every new animal is inserted, compare how many animals are in the shelter
-- with the shelter's capacity. If it's full, stop the INSERT with an error.
-- (If no shelter is registered yet, capacity is NULL and the check is skipped.)
USE shelterclinic_schema;

DROP TRIGGER IF EXISTS trg_animal_capacity;

DELIMITER $$

CREATE TRIGGER trg_animal_capacity
BEFORE INSERT ON animal
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM animal) >= (SELECT capacity FROM shelter) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'The shelter is at full capacity, so no more animals can be admitted.';
    END IF;
END$$

DELIMITER ;
