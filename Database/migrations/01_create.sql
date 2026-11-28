--
-- PostgreSQL database dump
--

\restrict I2zGjSLOVZ455WB7xNTZBGX3Bj2r4S5u0BITFH4C4WFyCkG0NwKUO7dBTjuf7bd

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: picture_max_3(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.picture_max_3() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.plantid IS NOT NULL THEN
        PERFORM 1 FROM plant WHERE id = NEW.plantid FOR UPDATE;
        IF (SELECT count(*) FROM picture WHERE plantid = NEW.plantid AND id <> NEW.id) >= 3 THEN
            RAISE EXCEPTION 'Roślina % ma już 3 zdjęcia', NEW.plantid USING ERRCODE = 'check_violation';
        END IF;

    ELSIF NEW.userinputid IS NOT NULL THEN
        PERFORM 1 FROM userinput WHERE id = NEW.userinputid FOR UPDATE;
        IF (SELECT count(*) FROM picture WHERE userinputid = NEW.userinputid AND id <> NEW.id) >= 3 THEN
            RAISE EXCEPTION 'Zgłoszenie % ma już 3 zdjęcia', NEW.userinputid USING ERRCODE = 'check_violation';
        END IF;

    ELSIF NEW.productid IS NOT NULL THEN
        PERFORM 1 FROM product WHERE id = NEW.productid FOR UPDATE;
        IF (SELECT count(*) FROM picture WHERE productid = NEW.productid AND id <> NEW.id) >= 3 THEN
            RAISE EXCEPTION 'Produkt % ma już 3 zdjęcia', NEW.productid USING ERRCODE = 'check_violation';
        END IF;

    ELSIF NEW.productinputid IS NOT NULL THEN
        PERFORM 1 FROM productinput WHERE id = NEW.productinputid FOR UPDATE;
        IF (SELECT count(*) FROM picture WHERE productinputid = NEW.productinputid AND id <> NEW.id) >= 3 THEN
            RAISE EXCEPTION 'Zgłoszenie produktu % ma już 3 zdjęcia', NEW.productinputid USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    RETURN NEW;
END $$;


--
-- Name: picture_max_3_per_plant(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.picture_max_3_per_plant() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  PERFORM 1 FROM plant WHERE id = NEW.plant_id FOR UPDATE;
  IF (SELECT count(*) FROM picture WHERE plantid = NEW.plant_id) >= 3 THEN
    RAISE EXCEPTION 'Roślina % ma już 3 zdjęcia', NEW.plant_id USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: activesubstance; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.activesubstance (
    id integer NOT NULL,
    activesubstance text NOT NULL
);


--
-- Name: activesubstance_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.activesubstance ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.activesubstance_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: administrationroute; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.administrationroute (
    id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: administrationroute_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.administrationroute ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.administrationroute_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: color; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.color (
    id integer NOT NULL,
    color character varying(50) NOT NULL,
    r integer NOT NULL,
    g integer NOT NULL,
    b integer NOT NULL
);


--
-- Name: color_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.color ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.color_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: contraindication; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contraindication (
    id integer NOT NULL,
    name character varying(1000) NOT NULL
);


--
-- Name: contraindication_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.contraindication ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.contraindication_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: disease; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.disease (
    id integer NOT NULL,
    name character varying(300) NOT NULL,
    symptoms text NOT NULL
);


--
-- Name: disease_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.disease ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.disease_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: flavour; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flavour (
    id integer NOT NULL,
    flavour character varying(50) NOT NULL
);


--
-- Name: flavour_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.flavour ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.flavour_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: flower; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flower (
    id integer NOT NULL,
    sizeincm numeric(5,2) NOT NULL,
    colorid integer NOT NULL,
    shapeid integer NOT NULL,
    flavourid integer,
    scentpower integer NOT NULL,
    "moreInfo" character varying(200),
    monthofharvestid integer
);


--
-- Name: flower_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.flower ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.flower_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: fruit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fruit (
    id integer NOT NULL,
    flavourid integer,
    shapeid integer NOT NULL,
    colorid integer NOT NULL,
    surfaceid integer NOT NULL,
    thicknessid integer NOT NULL,
    "moreInfo" character varying(200),
    monthofharvestid integer
);


--
-- Name: fruit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.fruit ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.fruit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: hat; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hat (
    id integer NOT NULL,
    colorid integer NOT NULL,
    shapeid integer NOT NULL,
    thicknessid integer NOT NULL,
    surfaceid integer NOT NULL,
    hasspots boolean NOT NULL,
    hasgills boolean NOT NULL,
    hasring boolean DEFAULT false NOT NULL,
    "moreInfo" character varying(200),
    monthofharvestid integer
);


--
-- Name: hat_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.hat ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.hat_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: healthproperty; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.healthproperty (
    id integer NOT NULL,
    property character varying(300) NOT NULL
);


--
-- Name: healthproperty_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.healthproperty ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.healthproperty_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: leaf; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.leaf (
    id integer NOT NULL,
    stripes boolean NOT NULL,
    spots boolean NOT NULL,
    holes boolean NOT NULL,
    leafshapeid integer NOT NULL,
    leafcolorid integer NOT NULL,
    surfaceid integer NOT NULL,
    leaflength numeric(3,0) NOT NULL,
    thicknessid integer NOT NULL,
    flavourid integer,
    "moreInfo" character varying(200),
    monthofharvestid integer
);


--
-- Name: leaf_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.leaf ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.leaf_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: monthofharvest; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.monthofharvest (
    id integer NOT NULL,
    monthname character varying(30) NOT NULL,
    CONSTRAINT monthofharvest_id_check CHECK (((id >= 1) AND (id <= 12)))
);


--
-- Name: occurance; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.occurance (
    id integer NOT NULL,
    occurance character varying(150) NOT NULL
);


--
-- Name: occurance_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.occurance ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.occurance_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: picture; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.picture (
    id integer NOT NULL,
    plantid integer,
    picturelink text NOT NULL,
    zrodlo character varying(200),
    czyglownezdjecie boolean DEFAULT false CONSTRAINT "picture_czyGlowneZdjecie_not_null" NOT NULL,
    userinputid integer,
    productid integer,
    productinputid integer,
    CONSTRAINT picture_one_owner CHECK ((num_nonnulls(plantid, userinputid, productid, productinputid) = 1))
);


--
-- Name: picture_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.picture ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.picture_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: plant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plant (
    id integer NOT NULL,
    name character varying(50) NOT NULL,
    polishname character varying(50) NOT NULL,
    latinname character varying(50),
    subriquet character varying(50),
    planttypeid integer NOT NULL,
    sapid integer,
    rootid integer,
    stalkid integer,
    occuranceid integer NOT NULL,
    hatid integer,
    leafid integer,
    flowerid integer,
    fruitid integer,
    poisonabilityid integer,
    "moreInfo" character varying(200),
    monthofharvestid integer
);


--
-- Name: plant_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.plant ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.plant_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: plant_product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plant_product (
    id integer NOT NULL,
    plantsid integer,
    productsid integer NOT NULL,
    userinputid integer,
    CONSTRAINT plant_product_one_plant CHECK (((plantsid IS NULL) <> (userinputid IS NULL)))
);


--
-- Name: plant_product_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.plant_product ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.plant_product_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: plant_similarplant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plant_similarplant (
    plantid integer NOT NULL,
    similarplantid integer NOT NULL,
    CONSTRAINT plant_similarplant_noself CHECK ((plantid <> similarplantid))
);


--
-- Name: planttype; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.planttype (
    id integer NOT NULL,
    name character varying(50) NOT NULL
);


--
-- Name: planttype_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.planttype ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.planttype_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: poisonability; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.poisonability (
    id integer NOT NULL,
    description character varying(300) NOT NULL
);


--
-- Name: poisonability_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.poisonability ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.poisonability_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product (
    id integer NOT NULL,
    name character varying(300) NOT NULL,
    recipe text NOT NULL,
    producttypeid integer NOT NULL,
    dosage character varying(1000),
    source character varying(500)
);


--
-- Name: product_activesubstance; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_activesubstance (
    productid integer NOT NULL,
    activesubstanceid integer NOT NULL
);


--
-- Name: product_administrationroute; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_administrationroute (
    productid integer NOT NULL,
    administrationrouteid integer NOT NULL
);


--
-- Name: product_contraindication; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_contraindication (
    productid integer NOT NULL,
    contraindicationid integer NOT NULL
);


--
-- Name: product_disease; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_disease (
    productid integer NOT NULL,
    diseaseid integer NOT NULL
);


--
-- Name: product_healthproperty; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_healthproperty (
    productid integer NOT NULL,
    healthpropertyid integer NOT NULL
);


--
-- Name: product_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.product ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.product_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: productinput; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.productinput (
    id integer NOT NULL,
    inputdata jsonb NOT NULL,
    createdat timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: productinput_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.productinput ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.productinput_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: producttype; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.producttype (
    id integer NOT NULL,
    name character varying(100) NOT NULL
);


--
-- Name: producttype_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.producttype ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.producttype_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: root; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.root (
    id integer NOT NULL,
    colorid integer NOT NULL,
    surfaceid integer NOT NULL,
    thicknessid integer NOT NULL,
    "isHollow" boolean DEFAULT false NOT NULL,
    "moreInfo" character varying(200),
    monthofharvestid integer
);


--
-- Name: root_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.root ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.root_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sap (
    id integer NOT NULL,
    colorid integer NOT NULL,
    leavesstains boolean NOT NULL,
    sticky boolean NOT NULL,
    "moreInfo" character varying(200),
    monthofharvestid integer
);


--
-- Name: sap_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.sap ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sap_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: shape; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.shape (
    id integer NOT NULL,
    shape character varying(50) NOT NULL
);


--
-- Name: shape_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.shape ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.shape_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: stalk; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stalk (
    id integer NOT NULL,
    shapeid integer NOT NULL,
    colorid integer NOT NULL,
    surfaceid integer NOT NULL,
    "isHollow" boolean DEFAULT false NOT NULL,
    "moreInfo" character varying(200),
    monthofharvestid integer
);


--
-- Name: stalk_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.stalk ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.stalk_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: surface; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.surface (
    id integer NOT NULL,
    surface character varying(50) NOT NULL
);


--
-- Name: surface_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.surface ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.surface_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: thickness; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.thickness (
    id integer NOT NULL,
    thickness character varying(50) NOT NULL
);


--
-- Name: thickness_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.thickness ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.thickness_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: userinput; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.userinput (
    id integer NOT NULL,
    inputdata jsonb NOT NULL
);


--
-- Name: userinput_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.userinput ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.userinput_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: activesubstance activesubstance_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activesubstance
    ADD CONSTRAINT activesubstance_pk PRIMARY KEY (id);


--
-- Name: administrationroute administrationroute_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.administrationroute
    ADD CONSTRAINT administrationroute_pk PRIMARY KEY (id);


--
-- Name: color color_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.color
    ADD CONSTRAINT color_pk PRIMARY KEY (id);


--
-- Name: contraindication contraindication_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contraindication
    ADD CONSTRAINT contraindication_pk PRIMARY KEY (id);


--
-- Name: disease disease_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disease
    ADD CONSTRAINT disease_pk PRIMARY KEY (id);


--
-- Name: flavour flavour_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flavour
    ADD CONSTRAINT flavour_pk PRIMARY KEY (id);


--
-- Name: flower flower_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flower
    ADD CONSTRAINT flower_pk PRIMARY KEY (id);


--
-- Name: fruit fruit_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fruit
    ADD CONSTRAINT fruit_pk PRIMARY KEY (id);


--
-- Name: hat hat_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hat
    ADD CONSTRAINT hat_pk PRIMARY KEY (id);


--
-- Name: healthproperty healthproperty_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.healthproperty
    ADD CONSTRAINT healthproperty_pk PRIMARY KEY (id);


--
-- Name: leaf leaf_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leaf
    ADD CONSTRAINT leaf_pk PRIMARY KEY (id);


--
-- Name: monthofharvest monthofharvest_monthname_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.monthofharvest
    ADD CONSTRAINT monthofharvest_monthname_key UNIQUE (monthname);


--
-- Name: monthofharvest monthofharvest_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.monthofharvest
    ADD CONSTRAINT monthofharvest_pkey PRIMARY KEY (id);


--
-- Name: occurance occurance_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.occurance
    ADD CONSTRAINT occurance_pk PRIMARY KEY (id);


--
-- Name: picture picture_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.picture
    ADD CONSTRAINT picture_pk PRIMARY KEY (id);


--
-- Name: plant plant_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT plant_pk PRIMARY KEY (id);


--
-- Name: plant_product plant_product_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_product
    ADD CONSTRAINT plant_product_pk PRIMARY KEY (id);


--
-- Name: plant_similarplant plant_similarplant_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_similarplant
    ADD CONSTRAINT plant_similarplant_pk PRIMARY KEY (plantid, similarplantid);


--
-- Name: planttype planttype_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.planttype
    ADD CONSTRAINT planttype_pk PRIMARY KEY (id);


--
-- Name: poisonability poisonability_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poisonability
    ADD CONSTRAINT poisonability_pk PRIMARY KEY (id);


--
-- Name: product_activesubstance product_activesubstance_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_activesubstance
    ADD CONSTRAINT product_activesubstance_pk PRIMARY KEY (productid, activesubstanceid);


--
-- Name: product_administrationroute product_administrationroute_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_administrationroute
    ADD CONSTRAINT product_administrationroute_pk PRIMARY KEY (productid, administrationrouteid);


--
-- Name: product_contraindication product_contraindication_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_contraindication
    ADD CONSTRAINT product_contraindication_pk PRIMARY KEY (productid, contraindicationid);


--
-- Name: product_disease product_disease_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_disease
    ADD CONSTRAINT product_disease_pk PRIMARY KEY (productid, diseaseid);


--
-- Name: product_healthproperty product_healthproperty_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_healthproperty
    ADD CONSTRAINT product_healthproperty_pk PRIMARY KEY (productid, healthpropertyid);


--
-- Name: product product_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_pk PRIMARY KEY (id);


--
-- Name: productinput productinput_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.productinput
    ADD CONSTRAINT productinput_pkey PRIMARY KEY (id);


--
-- Name: producttype producttype_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producttype
    ADD CONSTRAINT producttype_pk PRIMARY KEY (id);


--
-- Name: root root_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.root
    ADD CONSTRAINT root_pk PRIMARY KEY (id);


--
-- Name: sap sap_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sap
    ADD CONSTRAINT sap_pk PRIMARY KEY (id);


--
-- Name: shape shape_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shape
    ADD CONSTRAINT shape_pk PRIMARY KEY (id);


--
-- Name: stalk stalk_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stalk
    ADD CONSTRAINT stalk_pk PRIMARY KEY (id);


--
-- Name: surface surface_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.surface
    ADD CONSTRAINT surface_pk PRIMARY KEY (id);


--
-- Name: thickness thicknesse_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.thickness
    ADD CONSTRAINT thicknesse_pk PRIMARY KEY (id);


--
-- Name: userinput userinput_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.userinput
    ADD CONSTRAINT userinput_pkey PRIMARY KEY (id);


--
-- Name: activesubstance_name_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX activesubstance_name_unique ON public.activesubstance USING btree (lower(activesubstance));


--
-- Name: administrationroute_name_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX administrationroute_name_unique ON public.administrationroute USING btree (lower((name)::text));


--
-- Name: contraindication_name_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX contraindication_name_unique ON public.contraindication USING btree (lower((name)::text));


--
-- Name: disease_name_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX disease_name_unique ON public.disease USING btree (lower((name)::text));


--
-- Name: healthproperty_property_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX healthproperty_property_unique ON public.healthproperty USING btree (lower((property)::text));


--
-- Name: picture_one_main_per_plant; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX picture_one_main_per_plant ON public.picture USING btree (plantid) WHERE (czyglownezdjecie AND (plantid IS NOT NULL));


--
-- Name: picture_one_main_per_product; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX picture_one_main_per_product ON public.picture USING btree (productid) WHERE (czyglownezdjecie AND (productid IS NOT NULL));


--
-- Name: picture_one_main_per_productinput; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX picture_one_main_per_productinput ON public.picture USING btree (productinputid) WHERE (czyglownezdjecie AND (productinputid IS NOT NULL));


--
-- Name: picture_one_main_per_userinput; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX picture_one_main_per_userinput ON public.picture USING btree (userinputid) WHERE (czyglownezdjecie AND (userinputid IS NOT NULL));


--
-- Name: picture_plantid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX picture_plantid_idx ON public.picture USING btree (plantid);


--
-- Name: picture_productid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX picture_productid_idx ON public.picture USING btree (productid);


--
-- Name: picture_productinputid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX picture_productinputid_idx ON public.picture USING btree (productinputid);


--
-- Name: picture_userinputid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX picture_userinputid_idx ON public.picture USING btree (userinputid);


--
-- Name: plant_product_plantsid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plant_product_plantsid_idx ON public.plant_product USING btree (plantsid);


--
-- Name: plant_product_unique_plant; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX plant_product_unique_plant ON public.plant_product USING btree (productsid, plantsid) WHERE (plantsid IS NOT NULL);


--
-- Name: plant_product_unique_userinput; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX plant_product_unique_userinput ON public.plant_product USING btree (productsid, userinputid) WHERE (userinputid IS NOT NULL);


--
-- Name: plant_product_userinputid_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plant_product_userinputid_idx ON public.plant_product USING btree (userinputid);


--
-- Name: product_activesubstance_as_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_activesubstance_as_idx ON public.product_activesubstance USING btree (activesubstanceid);


--
-- Name: product_administrationroute_route_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_administrationroute_route_idx ON public.product_administrationroute USING btree (administrationrouteid);


--
-- Name: product_contraindication_ci_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_contraindication_ci_idx ON public.product_contraindication USING btree (contraindicationid);


--
-- Name: product_disease_disease_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_disease_disease_idx ON public.product_disease USING btree (diseaseid);


--
-- Name: product_healthproperty_hp_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_healthproperty_hp_idx ON public.product_healthproperty USING btree (healthpropertyid);


--
-- Name: producttype_name_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX producttype_name_unique ON public.producttype USING btree (lower((name)::text));


--
-- Name: picture trg_picture_max_3; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_picture_max_3 BEFORE INSERT OR UPDATE OF plantid, userinputid, productid, productinputid ON public.picture FOR EACH ROW EXECUTE FUNCTION public.picture_max_3();


--
-- Name: plant entity_occurance; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT entity_occurance FOREIGN KEY (occuranceid) REFERENCES public.occurance(id);


--
-- Name: plant entity_root; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT entity_root FOREIGN KEY (rootid) REFERENCES public.root(id);


--
-- Name: plant entity_sap; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT entity_sap FOREIGN KEY (sapid) REFERENCES public.sap(id);


--
-- Name: plant entity_stalk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT entity_stalk FOREIGN KEY (stalkid) REFERENCES public.stalk(id);


--
-- Name: flower flower_dictcolor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flower
    ADD CONSTRAINT flower_dictcolor FOREIGN KEY (colorid) REFERENCES public.color(id);


--
-- Name: flower flower_dictshape; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flower
    ADD CONSTRAINT flower_dictshape FOREIGN KEY (shapeid) REFERENCES public.shape(id);


--
-- Name: flower flower_monthofharvestid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flower
    ADD CONSTRAINT flower_monthofharvestid_fkey FOREIGN KEY (monthofharvestid) REFERENCES public.monthofharvest(id);


--
-- Name: flower flowers_flavours; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flower
    ADD CONSTRAINT flowers_flavours FOREIGN KEY (flavourid) REFERENCES public.flavour(id);


--
-- Name: fruit fruit_dictcolor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fruit
    ADD CONSTRAINT fruit_dictcolor FOREIGN KEY (colorid) REFERENCES public.color(id);


--
-- Name: fruit fruit_dictshape; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fruit
    ADD CONSTRAINT fruit_dictshape FOREIGN KEY (shapeid) REFERENCES public.shape(id);


--
-- Name: fruit fruit_dictsurface; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fruit
    ADD CONSTRAINT fruit_dictsurface FOREIGN KEY (surfaceid) REFERENCES public.surface(id);


--
-- Name: fruit fruit_flavor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fruit
    ADD CONSTRAINT fruit_flavor FOREIGN KEY (flavourid) REFERENCES public.flavour(id);


--
-- Name: fruit fruit_monthofharvestid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fruit
    ADD CONSTRAINT fruit_monthofharvestid_fkey FOREIGN KEY (monthofharvestid) REFERENCES public.monthofharvest(id);


--
-- Name: fruit fruit_thickness; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fruit
    ADD CONSTRAINT fruit_thickness FOREIGN KEY (thicknessid) REFERENCES public.thickness(id);


--
-- Name: hat hat_dictcolor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hat
    ADD CONSTRAINT hat_dictcolor FOREIGN KEY (colorid) REFERENCES public.color(id);


--
-- Name: hat hat_dictshape; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hat
    ADD CONSTRAINT hat_dictshape FOREIGN KEY (shapeid) REFERENCES public.shape(id);


--
-- Name: hat hat_dictsurface; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hat
    ADD CONSTRAINT hat_dictsurface FOREIGN KEY (surfaceid) REFERENCES public.surface(id);


--
-- Name: hat hat_monthofharvestid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hat
    ADD CONSTRAINT hat_monthofharvestid_fkey FOREIGN KEY (monthofharvestid) REFERENCES public.monthofharvest(id);


--
-- Name: hat hat_thickness; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hat
    ADD CONSTRAINT hat_thickness FOREIGN KEY (thicknessid) REFERENCES public.thickness(id);


--
-- Name: leaf leaf_dictsurface; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leaf
    ADD CONSTRAINT leaf_dictsurface FOREIGN KEY (surfaceid) REFERENCES public.surface(id);


--
-- Name: leaf leaf_leafcolor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leaf
    ADD CONSTRAINT leaf_leafcolor FOREIGN KEY (leafcolorid) REFERENCES public.color(id);


--
-- Name: leaf leaf_leafshape; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leaf
    ADD CONSTRAINT leaf_leafshape FOREIGN KEY (leafshapeid) REFERENCES public.shape(id);


--
-- Name: leaf leaf_monthofharvestid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leaf
    ADD CONSTRAINT leaf_monthofharvestid_fkey FOREIGN KEY (monthofharvestid) REFERENCES public.monthofharvest(id);


--
-- Name: leaf leaf_thickness; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leaf
    ADD CONSTRAINT leaf_thickness FOREIGN KEY (thicknessid) REFERENCES public.thickness(id);


--
-- Name: leaf leafs_flavours; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leaf
    ADD CONSTRAINT leafs_flavours FOREIGN KEY (flavourid) REFERENCES public.flavour(id);


--
-- Name: picture picture_product; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.picture
    ADD CONSTRAINT picture_product FOREIGN KEY (productid) REFERENCES public.product(id) ON DELETE CASCADE;


--
-- Name: picture picture_productinput; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.picture
    ADD CONSTRAINT picture_productinput FOREIGN KEY (productinputid) REFERENCES public.productinput(id) ON DELETE CASCADE;


--
-- Name: picture picture_userinput; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.picture
    ADD CONSTRAINT picture_userinput FOREIGN KEY (userinputid) REFERENCES public.userinput(id) ON DELETE CASCADE;


--
-- Name: picture picture_userinputid; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.picture
    ADD CONSTRAINT picture_userinputid FOREIGN KEY (userinputid) REFERENCES public.userinput(id) ON DELETE CASCADE;


--
-- Name: picture pictures_plants; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.picture
    ADD CONSTRAINT pictures_plants FOREIGN KEY (plantid) REFERENCES public.plant(id);


--
-- Name: plant plant_monthofharvestid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT plant_monthofharvestid_fkey FOREIGN KEY (monthofharvestid) REFERENCES public.monthofharvest(id);


--
-- Name: plant_product plant_product_userinput; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_product
    ADD CONSTRAINT plant_product_userinput FOREIGN KEY (userinputid) REFERENCES public.userinput(id) ON DELETE CASCADE;


--
-- Name: plant_similarplant plant_similarplant_plant; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_similarplant
    ADD CONSTRAINT plant_similarplant_plant FOREIGN KEY (plantid) REFERENCES public.plant(id);


--
-- Name: plant_similarplant plant_similarplant_similarplant; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_similarplant
    ADD CONSTRAINT plant_similarplant_similarplant FOREIGN KEY (similarplantid) REFERENCES public.plant(id);


--
-- Name: plant plants_flower; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT plants_flower FOREIGN KEY (flowerid) REFERENCES public.flower(id);


--
-- Name: plant plants_fruit; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT plants_fruit FOREIGN KEY (fruitid) REFERENCES public.fruit(id);


--
-- Name: plant plants_hat; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT plants_hat FOREIGN KEY (hatid) REFERENCES public.hat(id);


--
-- Name: plant plants_leaf; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT plants_leaf FOREIGN KEY (leafid) REFERENCES public.leaf(id);


--
-- Name: plant plants_poisonability; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT plants_poisonability FOREIGN KEY (poisonabilityid) REFERENCES public.poisonability(id);


--
-- Name: plant_product plants_properties_plants; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_product
    ADD CONSTRAINT plants_properties_plants FOREIGN KEY (plantsid) REFERENCES public.plant(id);


--
-- Name: plant_product plants_properties_products; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_product
    ADD CONSTRAINT plants_properties_products FOREIGN KEY (productsid) REFERENCES public.product(id) ON DELETE CASCADE;


--
-- Name: plant plants_type; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant
    ADD CONSTRAINT plants_type FOREIGN KEY (planttypeid) REFERENCES public.planttype(id);


--
-- Name: product_activesubstance product_activesubstance_as; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_activesubstance
    ADD CONSTRAINT product_activesubstance_as FOREIGN KEY (activesubstanceid) REFERENCES public.activesubstance(id);


--
-- Name: product_activesubstance product_activesubstance_product; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_activesubstance
    ADD CONSTRAINT product_activesubstance_product FOREIGN KEY (productid) REFERENCES public.product(id) ON DELETE CASCADE;


--
-- Name: product_administrationroute product_administrationroute_product; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_administrationroute
    ADD CONSTRAINT product_administrationroute_product FOREIGN KEY (productid) REFERENCES public.product(id) ON DELETE CASCADE;


--
-- Name: product_administrationroute product_administrationroute_route; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_administrationroute
    ADD CONSTRAINT product_administrationroute_route FOREIGN KEY (administrationrouteid) REFERENCES public.administrationroute(id);


--
-- Name: product_contraindication product_contraindication_ci; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_contraindication
    ADD CONSTRAINT product_contraindication_ci FOREIGN KEY (contraindicationid) REFERENCES public.contraindication(id);


--
-- Name: product_contraindication product_contraindication_product; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_contraindication
    ADD CONSTRAINT product_contraindication_product FOREIGN KEY (productid) REFERENCES public.product(id) ON DELETE CASCADE;


--
-- Name: product_disease product_disease_disease; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_disease
    ADD CONSTRAINT product_disease_disease FOREIGN KEY (diseaseid) REFERENCES public.disease(id);


--
-- Name: product_disease product_disease_product; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_disease
    ADD CONSTRAINT product_disease_product FOREIGN KEY (productid) REFERENCES public.product(id) ON DELETE CASCADE;


--
-- Name: product_healthproperty product_healthproperty_hp; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_healthproperty
    ADD CONSTRAINT product_healthproperty_hp FOREIGN KEY (healthpropertyid) REFERENCES public.healthproperty(id);


--
-- Name: product_healthproperty product_healthproperty_product; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_healthproperty
    ADD CONSTRAINT product_healthproperty_product FOREIGN KEY (productid) REFERENCES public.product(id) ON DELETE CASCADE;


--
-- Name: product products_producttypes; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT products_producttypes FOREIGN KEY (producttypeid) REFERENCES public.producttype(id);


--
-- Name: root root_dictcolor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.root
    ADD CONSTRAINT root_dictcolor FOREIGN KEY (colorid) REFERENCES public.color(id);


--
-- Name: root root_dictsurface; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.root
    ADD CONSTRAINT root_dictsurface FOREIGN KEY (surfaceid) REFERENCES public.surface(id);


--
-- Name: root root_monthofharvestid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.root
    ADD CONSTRAINT root_monthofharvestid_fkey FOREIGN KEY (monthofharvestid) REFERENCES public.monthofharvest(id);


--
-- Name: root root_thickness; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.root
    ADD CONSTRAINT root_thickness FOREIGN KEY (thicknessid) REFERENCES public.thickness(id);


--
-- Name: sap sap_dictcolor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sap
    ADD CONSTRAINT sap_dictcolor FOREIGN KEY (colorid) REFERENCES public.color(id);


--
-- Name: sap sap_monthofharvestid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sap
    ADD CONSTRAINT sap_monthofharvestid_fkey FOREIGN KEY (monthofharvestid) REFERENCES public.monthofharvest(id);


--
-- Name: stalk stalk_dictcolor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stalk
    ADD CONSTRAINT stalk_dictcolor FOREIGN KEY (colorid) REFERENCES public.color(id);


--
-- Name: stalk stalk_dictshape; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stalk
    ADD CONSTRAINT stalk_dictshape FOREIGN KEY (shapeid) REFERENCES public.shape(id);


--
-- Name: stalk stalk_dictsurface; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stalk
    ADD CONSTRAINT stalk_dictsurface FOREIGN KEY (surfaceid) REFERENCES public.surface(id);


--
-- Name: stalk stalk_monthofharvestid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stalk
    ADD CONSTRAINT stalk_monthofharvestid_fkey FOREIGN KEY (monthofharvestid) REFERENCES public.monthofharvest(id);


--
-- PostgreSQL database dump complete
--

\unrestrict I2zGjSLOVZ455WB7xNTZBGX3Bj2r4S5u0BITFH4C4WFyCkG0NwKUO7dBTjuf7bd

