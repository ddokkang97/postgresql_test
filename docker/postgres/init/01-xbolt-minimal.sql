CREATE SCHEMA IF NOT EXISTS xboltadm;

CREATE OR REPLACE FUNCTION xboltadm.fn_getmyabspathforlist(p_item_id bigint, p_language_id text)
RETURNS text
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT ''::text;
$$;

CREATE TABLE IF NOT EXISTS xboltadm.tb_model (
    modelid bigint PRIMARY KEY,
    modeltypecode varchar(40),
    itemid varchar(50),
    status varchar(20),
    blocked boolean,
    ispublic boolean,
    mtcategory varchar(40),
    dx integer,
    dy integer,
    ismodel boolean,
    changesetid bigint,
    zoom numeric(10,2),
    lastupdated timestamp
);

CREATE TABLE IF NOT EXISTS xboltadm.tb_model_txt (
    modelid bigint,
    languageid varchar(10),
    name varchar(255),
    modelxml text,
    PRIMARY KEY (modelid, languageid)
);

CREATE TABLE IF NOT EXISTS xboltadm.tb_dictionary (
    typecode varchar(40),
    languageid varchar(10),
    category varchar(40),
    name varchar(255)
);

CREATE TABLE IF NOT EXISTS xboltadm.tb_model_type (
    modeltypecode varchar(40) PRIMARY KEY,
    menuid bigint,
    zoomoption varchar(255)
);

CREATE TABLE IF NOT EXISTS xboltadm.tb_menu (
    menuid bigint PRIMARY KEY,
    url varchar(500)
);

CREATE TABLE IF NOT EXISTS xboltadm.tb_element (
    elementid bigint PRIMARY KEY,
    modelid bigint,
    link bigint,
    objectid bigint,
    sortnum integer,
    categorycode varchar(20),
    fromid bigint,
    toid bigint,
    parent bigint,
    classcode varchar(40)
);

CREATE TABLE IF NOT EXISTS xboltadm.tb_item (
    itemid bigint PRIMARY KEY,
    identifier varchar(100),
    classcode varchar(40),
    itemtypecode varchar(40),
    companyid bigint,
    ownerteamid bigint,
    authorid bigint,
    status varchar(20),
    blocked boolean,
    deleted boolean,
    lastupdated timestamp
);

CREATE TABLE IF NOT EXISTS xboltadm.tb_item_attr (
    itemid bigint,
    attrtypecode varchar(20),
    languageid varchar(10),
    plaintext text
);

CREATE TABLE IF NOT EXISTS xboltadm.tb_item_class (
    itemclasscode varchar(40) PRIMARY KEY,
    icon varchar(255)
);

CREATE TABLE IF NOT EXISTS xboltadm.tb_item_type (
    itemtypecode varchar(40) PRIMARY KEY,
    icon varchar(255)
);

CREATE TABLE IF NOT EXISTS xboltadm.tb_member (
    memberid bigint PRIMARY KEY,
    name varchar(255),
    nameen varchar(255)
);

CREATE TABLE IF NOT EXISTS xboltadm.tb_team_txt (
    teamid bigint,
    languageid varchar(10),
    name varchar(255),
    PRIMARY KEY (teamid, languageid)
);

INSERT INTO xboltadm.tb_model (
    modelid, modeltypecode, itemid, status, blocked, ispublic, mtcategory,
    dx, dy, ismodel, changesetid, zoom, lastupdated
)
VALUES (
    1, 'MT_TEST', 'ITEM_1', 'ACT', false, true, 'MC_TEST',
    0, 0, true, 1, 1.0, now()
)
ON CONFLICT (modelid) DO NOTHING;

INSERT INTO xboltadm.tb_model_txt (modelid, languageid, name, modelxml)
VALUES (1, '1042', 'Test Model', '<model/>')
ON CONFLICT (modelid, languageid) DO NOTHING;

INSERT INTO xboltadm.tb_model_type (modeltypecode, menuid, zoomoption)
VALUES ('MT_TEST', 1, '')
ON CONFLICT (modeltypecode) DO NOTHING;

INSERT INTO xboltadm.tb_menu (menuid, url)
VALUES (1, '/test/menu')
ON CONFLICT (menuid) DO NOTHING;

INSERT INTO xboltadm.tb_dictionary (typecode, languageid, category, name)
VALUES
    ('MT_TEST', '1042', 'MTP', 'Model Type Test'),
    ('MC_TEST', '1042', 'MTC', 'Model Category Test'),
    ('ACT', '1042', 'ITMSTS', 'Active')
ON CONFLICT DO NOTHING;
