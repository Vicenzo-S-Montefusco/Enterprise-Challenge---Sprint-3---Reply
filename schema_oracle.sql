-- Industrial Sensors Database - Oracle SQL DDL
-- Author: ChatGPT (for Hermes Reply Challenge - Phase 5)

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE ALERT CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE MAINTENANCE_EVENT CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE READING CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE SENSOR CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE SENSOR_TYPE CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE EQUIPMENT CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE PLANT CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL; END;
/

CREATE TABLE PLANT (
  plant_id      NUMBER(10)        PRIMARY KEY,
  name          VARCHAR2(100)     NOT NULL,
  location      VARCHAR2(100)
);

CREATE TABLE EQUIPMENT (
  equipment_id  NUMBER(10)        PRIMARY KEY,
  plant_id      NUMBER(10)        NOT NULL,
  name          VARCHAR2(100)     NOT NULL,
  model         VARCHAR2(60),
  install_date  DATE,
  CONSTRAINT fk_equipment_plant FOREIGN KEY (plant_id)
    REFERENCES PLANT(plant_id)
);

CREATE TABLE SENSOR_TYPE (
  sensor_type_id NUMBER(10)       PRIMARY KEY,
  name           VARCHAR2(60)     NOT NULL,
  unit           VARCHAR2(20)     NOT NULL
);

CREATE TABLE SENSOR (
  sensor_id       NUMBER(10)      PRIMARY KEY,
  equipment_id    NUMBER(10)      NOT NULL,
  sensor_type_id  NUMBER(10)      NOT NULL,
  serial_number   VARCHAR2(60)    UNIQUE,
  min_operating   NUMBER(12,4),
  max_operating   NUMBER(12,4),
  sampling_hz     NUMBER(6,2),
  CONSTRAINT fk_sensor_equipment FOREIGN KEY (equipment_id)
    REFERENCES EQUIPMENT(equipment_id),
  CONSTRAINT fk_sensor_type FOREIGN KEY (sensor_type_id)
    REFERENCES SENSOR_TYPE(sensor_type_id),
  CONSTRAINT chk_operating_range CHECK (
    min_operating IS NULL OR max_operating IS NULL OR min_operating < max_operating
  )
);

CREATE TABLE READING (
  reading_id   NUMBER(20)         PRIMARY KEY,
  sensor_id    NUMBER(10)         NOT NULL,
  reading_ts   TIMESTAMP          NOT NULL,
  value        NUMBER(18,6)       NOT NULL,
  CONSTRAINT fk_reading_sensor FOREIGN KEY (sensor_id)
    REFERENCES SENSOR(sensor_id)
);

CREATE TABLE MAINTENANCE_EVENT (
  maintenance_id NUMBER(20)       PRIMARY KEY,
  equipment_id   NUMBER(10)       NOT NULL,
  event_ts       TIMESTAMP        NOT NULL,
  event_type     VARCHAR2(60)     NOT NULL,
  notes          VARCHAR2(4000),
  CONSTRAINT fk_me_equipment FOREIGN KEY (equipment_id)
    REFERENCES EQUIPMENT(equipment_id)
);

CREATE TABLE ALERT (
  alert_id    NUMBER(20)          PRIMARY KEY,
  sensor_id   NUMBER(10)          NOT NULL,
  alert_ts    TIMESTAMP           NOT NULL,
  severity    VARCHAR2(20)        NOT NULL,
  message     VARCHAR2(400),
  CONSTRAINT fk_alert_sensor FOREIGN KEY (sensor_id)
    REFERENCES SENSOR(sensor_id),
  CONSTRAINT chk_severity CHECK (severity IN ('LOW','MEDIUM','HIGH','CRITICAL'))
);

CREATE INDEX idx_reading_sensor_ts ON READING(sensor_id, reading_ts);
CREATE INDEX idx_alert_sensor_ts ON ALERT(sensor_id, alert_ts);

INSERT INTO PLANT (plant_id, name, location) VALUES (1, 'Fortaleza Plant', 'CE');
INSERT INTO EQUIPMENT (equipment_id, plant_id, name, model, install_date)
VALUES (100, 1, 'Compressor A', 'COMP-X', DATE '2023-07-01');
INSERT INTO EQUIPMENT (equipment_id, plant_id, name, model, install_date)
VALUES (101, 1, 'Motor B', 'MTR-200', DATE '2024-01-15');

INSERT INTO SENSOR_TYPE (sensor_type_id, name, unit) VALUES (10, 'Temperature', 'C');
INSERT INTO SENSOR_TYPE (sensor_type_id, name, unit) VALUES (11, 'Vibration', 'g');
INSERT INTO SENSOR_TYPE (sensor_type_id, name, unit) VALUES (12, 'Current', 'A');
INSERT INTO SENSOR_TYPE (sensor_type_id, name, unit) VALUES (13, 'Humidity', '%');

INSERT INTO SENSOR (sensor_id, equipment_id, sensor_type_id, serial_number, min_operating, max_operating, sampling_hz)
VALUES (1000, 100, 10, 'TEMP-AAA-001', -20, 120, 1);
INSERT INTO SENSOR (sensor_id, equipment_id, sensor_type_id, serial_number, min_operating, max_operating, sampling_hz)
VALUES (1001, 100, 11, 'VIB-AAA-002', 0, 10, 5);
INSERT INTO SENSOR (sensor_id, equipment_id, sensor_type_id, serial_number, min_operating, max_operating, sampling_hz)
VALUES (1002, 101, 12, 'CURR-BBB-003', 0, 100, 1);
INSERT INTO SENSOR (sensor_id, equipment_id, sensor_type_id, serial_number, min_operating, max_operating, sampling_hz)
VALUES (1003, 101, 13, 'HUM-BBB-004', 0, 100, 1);

COMMIT;
