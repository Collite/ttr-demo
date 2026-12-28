-- Direct pilot tables on an empty, isolated PostgreSQL 16 volume only.
-- Foreign keys are deliberately omitted: cross-table integrity is not established.
-- Retained primary keys, unique, check and non-null constraints are from the input DDL.
-- The five observation views are added by feeds.sql after the direct tables.
-- On any error psql exits; the uncommitted transaction must be rolled back.
-- Missing or excluded tables are not empty-table assertions:
--   gl_journal: held finance
--   promotion_result: held finance
--   document_golden: excluded scorer
--   return_receipt: absent
--   replacement_shipment: absent
--   cost_pool: held finance
--   cost_allocation: held finance
\set ON_ERROR_STOP on
CREATE SCHEMA hartland;
SET LOCAL search_path = hartland, pg_catalog;

CREATE TABLE hartland."legal_entity" (
    legal_entity_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    ico text NOT NULL,
    role text NOT NULL CHECK (role IN ('center', 'factory')),
    CONSTRAINT legal_entity_pkey PRIMARY KEY (legal_entity_id),
    CONSTRAINT legal_entity_code_key UNIQUE (code)
);

CREATE TABLE hartland."kraj" (
    kraj_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    CONSTRAINT kraj_pkey PRIMARY KEY (kraj_id),
    CONSTRAINT kraj_code_key UNIQUE (code)
);

CREATE TABLE hartland."okres" (
    okres_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    kraj_id bigint NOT NULL,
    parent_okres_id bigint,
    affluence_index numeric(4,3) NOT NULL,
    population integer NOT NULL,
    CONSTRAINT okres_pkey PRIMARY KEY (okres_id),
    CONSTRAINT okres_code_key UNIQUE (code)
);

CREATE TABLE hartland."site" (
    site_id bigint NOT NULL,
    code text NOT NULL,
    kind text NOT NULL CHECK (kind IN ('hq', 'factory', 'dc', 'shop')),
    legal_entity_id bigint NOT NULL,
    name text NOT NULL,
    town text NOT NULL,
    okres_id bigint NOT NULL,
    lat numeric(9,6) NOT NULL,
    lon numeric(9,6) NOT NULL,
    CONSTRAINT site_pkey PRIMARY KEY (site_id),
    CONSTRAINT site_code_key UNIQUE (code)
);

CREATE TABLE hartland."calendar" (
    day date NOT NULL,
    year integer NOT NULL,
    quarter integer NOT NULL,
    month integer NOT NULL,
    week integer NOT NULL,
    iso_year integer NOT NULL,
    weekday integer NOT NULL,
    weekday_cs text NOT NULL,
    is_working_day boolean NOT NULL,
    holiday_cs text,
    season text NOT NULL CHECK (season IN ('zima', 'jaro', 'léto', 'podzim')),
    CONSTRAINT calendar_pkey PRIMARY KEY (day)
);

CREATE TABLE hartland."cost_centre" (
    cost_centre_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    unit text NOT NULL CHECK (unit IN ('finance_admin', 'supply', 'delivery', 'sales', 'marketing')),
    site_id bigint,
    CONSTRAINT cost_centre_pkey PRIMARY KEY (cost_centre_id),
    CONSTRAINT cost_centre_code_key UNIQUE (code)
);

CREATE TABLE hartland."org_unit" (
    org_unit_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    parent_org_unit_id bigint,
    cost_centre_id bigint NOT NULL,
    CONSTRAINT org_unit_pkey PRIMARY KEY (org_unit_id),
    CONSTRAINT org_unit_code_key UNIQUE (code)
);

CREATE TABLE hartland."employee" (
    employee_id bigint NOT NULL,
    code text NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    org_unit_id bigint NOT NULL,
    role text NOT NULL CHECK (role IN ('rep', 'area_manager', 'kam', 'head_of_key_accounts', 'product_manager', 'dispatcher', 'buyer', 'finance', 'marketing', 'management', 'shop_manager')),
    manager_employee_id bigint,
    hired_on date NOT NULL,
    left_on date,
    CONSTRAINT employee_pkey PRIMARY KEY (employee_id),
    CONSTRAINT employee_code_key UNIQUE (code)
);

CREATE TABLE hartland."region" (
    region_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    area_manager_employee_id bigint NOT NULL,
    CONSTRAINT region_pkey PRIMARY KEY (region_id),
    CONSTRAINT region_code_key UNIQUE (code)
);

CREATE TABLE hartland."area" (
    area_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    region_id bigint NOT NULL,
    CONSTRAINT area_pkey PRIMARY KEY (area_id),
    CONSTRAINT area_code_key UNIQUE (code)
);

CREATE TABLE hartland."area_okres" (
    area_id bigint NOT NULL,
    okres_id bigint NOT NULL,
    CONSTRAINT area_okres_pkey PRIMARY KEY (area_id, okres_id),
    CONSTRAINT area_okres_okres_id_key UNIQUE (okres_id)
);

CREATE TABLE hartland."weather_daily" (
    region_id bigint NOT NULL,
    day date NOT NULL,
    temp_mean_c numeric(4,1) NOT NULL,
    precip_mm numeric(5,1) NOT NULL,
    snow boolean NOT NULL,
    severe boolean NOT NULL,
    CONSTRAINT weather_daily_pkey PRIMARY KEY (region_id, day)
);

CREATE TABLE hartland."chain" (
    chain_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    kind text NOT NULL CHECK (kind IN ('modern_trade', 'petrol', 'convenience_franchise', 'cooperative')),
    is_key_account boolean NOT NULL,
    CONSTRAINT chain_pkey PRIMARY KEY (chain_id),
    CONSTRAINT chain_code_key UNIQUE (code)
);

CREATE TABLE hartland."store" (
    store_id bigint NOT NULL,
    osm_id text NOT NULL,
    name text NOT NULL,
    brand text,
    chain_id bigint,
    store_class text NOT NULL CHECK (store_class IN ('hyper', 'super', 'discount', 'convenience', 'minimarket', 'village', 'petrol', 'horeca')),
    size_class text NOT NULL CHECK (size_class IN ('S', 'M', 'L')),
    street_type text NOT NULL CHECK (street_type IN ('high_street', 'residential', 'village', 'transport_hub', 'shopping_centre', 'petrol')),
    weekly_hours numeric(5,1) NOT NULL,
    sunday_open boolean NOT NULL,
    lat numeric(9,6) NOT NULL,
    lon numeric(9,6) NOT NULL,
    street text,
    town text,
    postcode text,
    okres_id bigint NOT NULL,
    area_id bigint NOT NULL,
    opened_on date,
    closed_on date,
    CONSTRAINT store_pkey PRIMARY KEY (store_id),
    CONSTRAINT store_osm_id_key UNIQUE (osm_id)
);

CREATE TABLE hartland."customer" (
    customer_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    channel text NOT NULL CHECK (channel IN ('big_retail', 'small_retail', 'gas_ka', 'own_shops', 'web', 'vending', 'horeca')),
    sub_channel text CHECK (sub_channel IN ('special_retail')),
    chain_id bigint,
    store_id bigint,
    okres_id bigint,
    legal_form text,
    vat_id text,
    payment_terms_days integer NOT NULL,
    credit_limit numeric(14,2),
    price_list_channel text NOT NULL CHECK (price_list_channel IN ('big_retail', 'small_retail', 'gas_ka', 'own_shops', 'web', 'vending', 'horeca')),
    since date,
    until date,
    status text NOT NULL CHECK (status IN ('potential', 'active', 'lost')),
    CONSTRAINT customer_pkey PRIMARY KEY (customer_id),
    CONSTRAINT customer_code_key UNIQUE (code)
);

CREATE TABLE hartland."document" (
    document_id bigint NOT NULL,
    code text NOT NULL,
    family text NOT NULL CHECK (family IN ('return_request', 'complaint', 'promotion_sheet', 'price_memo', 'product_announcement', 'policy', 'campaign_brief', 'competitor_note')),
    received_at timestamptz NOT NULL,
    channel text NOT NULL CHECK (channel IN ('email', 'web_form', 'letter_scan', 'internal')),
    sender_name text,
    sender_email text,
    sender_customer_id bigint,
    format text NOT NULL CHECK (format IN ('eml', 'md', 'docx', 'pdf', 'json', 'xlsx')),
    path text NOT NULL,
    sha256 text NOT NULL,
    language text NOT NULL CHECK (language IN ('cs', 'sk')),
    CONSTRAINT document_pkey PRIMARY KEY (document_id),
    CONSTRAINT document_code_key UNIQUE (code)
);

CREATE TABLE hartland."delivery_point" (
    delivery_point_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    store_id bigint,
    name text NOT NULL,
    street text,
    town text NOT NULL,
    postcode text,
    okres_id bigint NOT NULL,
    lat numeric(9,6),
    lon numeric(9,6),
    dc_site_id bigint NOT NULL,
    time_window_from time,
    time_window_to time,
    unloading_minutes integer NOT NULL,
    CONSTRAINT delivery_point_pkey PRIMARY KEY (delivery_point_id)
);

CREATE TABLE hartland."lifecycle_phase" (
    lifecycle_phase_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    phase text NOT NULL CHECK (phase IN ('potential', 'occasional', 'regular', 'vip', 'lost')),
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    reason text,
    CONSTRAINT lifecycle_phase_pkey PRIMARY KEY (lifecycle_phase_id)
);

CREATE TABLE hartland."competitor" (
    competitor_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    business text NOT NULL CHECK (business IN ('KAVA', 'KULINAR')),
    CONSTRAINT competitor_pkey PRIMARY KEY (competitor_id),
    CONSTRAINT competitor_code_key UNIQUE (code)
);

CREATE TABLE hartland."business" (
    business_id bigint NOT NULL,
    code text NOT NULL CHECK (code IN ('KAVA', 'KULINAR')),
    name text NOT NULL,
    CONSTRAINT business_pkey PRIMARY KEY (business_id),
    CONSTRAINT business_code_key UNIQUE (code)
);

CREATE TABLE hartland."brand" (
    brand_id bigint NOT NULL,
    business_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    CONSTRAINT brand_pkey PRIMARY KEY (brand_id),
    CONSTRAINT brand_code_key UNIQUE (code)
);

CREATE TABLE hartland."product_line" (
    product_line_id bigint NOT NULL,
    brand_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    is_premium boolean NOT NULL,
    is_professional boolean NOT NULL,
    max_agreed_discount_pct numeric(5,2) NOT NULL,
    CONSTRAINT product_line_pkey PRIMARY KEY (product_line_id),
    CONSTRAINT product_line_code_key UNIQUE (code)
);

CREATE TABLE hartland."product" (
    product_id bigint NOT NULL,
    product_line_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    CONSTRAINT product_pkey PRIMARY KEY (product_id),
    CONSTRAINT product_code_key UNIQUE (code)
);

CREATE TABLE hartland."competitor_product" (
    competitor_product_id bigint NOT NULL,
    competitor_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    equivalent_product_id bigint NOT NULL,
    strengths text NOT NULL,
    weaknesses text NOT NULL,
    typical_price numeric(14,2) NOT NULL,
    CONSTRAINT competitor_product_pkey PRIMARY KEY (competitor_product_id),
    CONSTRAINT competitor_product_code_key UNIQUE (code)
);

CREATE TABLE hartland."sku" (
    sku_id bigint NOT NULL,
    sku_code text NOT NULL,
    product_id bigint NOT NULL,
    name text NOT NULL,
    pack_format text NOT NULL CHECK (pack_format IN ('jar', 'refill', 'stick_box', 'bag', 'box', 'cup', 'pouch', 'tub', 'bucket', 'multipack')),
    net_weight_g integer NOT NULL,
    units_per_case integer NOT NULL,
    case_weight_kg numeric(8,3) NOT NULL,
    shelf_life_days integer NOT NULL,
    vat_rate numeric(5,2) NOT NULL,
    importance integer NOT NULL,
    is_professional boolean NOT NULL,
    launched_on date NOT NULL,
    delisted_on date,
    launch_document_id bigint,
    delist_document_id bigint,
    CONSTRAINT sku_pkey PRIMARY KEY (sku_id),
    CONSTRAINT sku_sku_code_key UNIQUE (sku_code)
);

CREATE TABLE hartland."channel_listing" (
    channel_listing_id bigint NOT NULL,
    channel text NOT NULL CHECK (channel IN ('big_retail', 'small_retail', 'gas_ka', 'own_shops', 'web', 'vending', 'horeca')),
    chain_id bigint,
    sku_id bigint NOT NULL,
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    listing_sequence integer NOT NULL,
    CONSTRAINT channel_listing_pkey PRIMARY KEY (channel_listing_id)
);

CREATE TABLE hartland."standard_price_list" (
    standard_price_list_id bigint NOT NULL,
    code text NOT NULL,
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    issued_by_employee_id bigint NOT NULL,
    document_id bigint,
    CONSTRAINT standard_price_list_pkey PRIMARY KEY (standard_price_list_id),
    CONSTRAINT standard_price_list_code_key UNIQUE (code)
);

CREATE TABLE hartland."standard_price" (
    standard_price_list_id bigint NOT NULL,
    sku_id bigint NOT NULL,
    price_case numeric(14,2) NOT NULL,
    price_piece numeric(14,2) NOT NULL,
    purchase_price_case numeric(14,2) NOT NULL,
    CONSTRAINT standard_price_pkey PRIMARY KEY (standard_price_list_id, sku_id)
);

CREATE TABLE hartland."channel_price_list" (
    channel_price_list_id bigint NOT NULL,
    channel text NOT NULL CHECK (channel IN ('big_retail', 'small_retail', 'gas_ka', 'own_shops', 'web', 'vending', 'horeca')),
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    factor numeric(5,3) NOT NULL,
    document_id bigint,
    CONSTRAINT channel_price_list_pkey PRIMARY KEY (channel_price_list_id),
    CONSTRAINT channel_price_list_channel_valid_from_key UNIQUE (channel, valid_from)
);

CREATE TABLE hartland."channel_price" (
    channel_price_list_id bigint NOT NULL,
    sku_id bigint NOT NULL,
    price_case numeric(14,2) NOT NULL,
    price_piece numeric(14,2) NOT NULL,
    is_override boolean NOT NULL,
    CONSTRAINT channel_price_pkey PRIMARY KEY (channel_price_list_id, sku_id)
);

CREATE TABLE hartland."customer_condition" (
    customer_id bigint NOT NULL,
    month date NOT NULL,
    prev_month_net_revenue numeric(14,2) NOT NULL,
    volume_tier text,
    volume_pct numeric(5,2) NOT NULL,
    prev_month_lines_bought integer NOT NULL,
    both_brands boolean NOT NULL,
    cross_sell_tier text,
    cross_sell_pct numeric(5,2) NOT NULL,
    CONSTRAINT customer_condition_pkey PRIMARY KEY (customer_id, month)
);

CREATE TABLE hartland."price_agreement" (
    price_agreement_id bigint NOT NULL,
    code text NOT NULL,
    customer_id bigint NOT NULL,
    sku_id bigint,
    product_line_id bigint,
    kind text NOT NULL CHECK (kind IN ('agreed_discount', 'individual_price', 'retro_bonus')),
    discount_pct numeric(5,2),
    price_case numeric(14,2),
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    agreed_by_employee_id bigint NOT NULL,
    budget_charge numeric(14,2),
    CONSTRAINT price_agreement_pkey PRIMARY KEY (price_agreement_id),
    CONSTRAINT price_agreement_code_key UNIQUE (code)
);

CREATE TABLE hartland."discount_budget" (
    employee_id bigint NOT NULL,
    quarter date NOT NULL,
    budget_amount numeric(14,2) NOT NULL,
    used_amount numeric(14,2) NOT NULL,
    CONSTRAINT discount_budget_pkey PRIMARY KEY (employee_id, quarter)
);

CREATE TABLE hartland."sales_plan" (
    sales_plan_id bigint NOT NULL,
    month date NOT NULL,
    channel text NOT NULL CHECK (channel IN ('big_retail', 'small_retail', 'gas_ka', 'own_shops', 'web', 'vending', 'horeca')),
    product_line_id bigint NOT NULL,
    customer_id bigint,
    area_id bigint,
    planned_cases numeric(12,3) NOT NULL,
    planned_net_revenue numeric(14,2) NOT NULL,
    version integer NOT NULL,
    CONSTRAINT sales_plan_pkey PRIMARY KEY (sales_plan_id)
);

CREATE TABLE hartland."supply_plan" (
    month date NOT NULL,
    sku_id bigint NOT NULL,
    dc_site_id bigint NOT NULL,
    planned_cases numeric(12,3) NOT NULL,
    CONSTRAINT supply_plan_pkey PRIMARY KEY (month, sku_id, dc_site_id)
);

CREATE TABLE hartland."stock_policy" (
    stock_policy_id bigint NOT NULL,
    sku_id bigint NOT NULL,
    dc_site_id bigint NOT NULL,
    min_days_cover numeric(5,1) NOT NULL,
    max_days_cover numeric(5,1) NOT NULL,
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    CONSTRAINT stock_policy_pkey PRIMARY KEY (stock_policy_id)
);

CREATE TABLE hartland."prompt_rule" (
    prompt_rule_id bigint NOT NULL,
    code text NOT NULL,
    kind text NOT NULL CHECK (kind IN ('mandatory_promotion', 'unsupplied_items', 'pos_placement', 'competitor_response', 'ai_tip', 'debt')),
    parameters text NOT NULL,
    priority integer NOT NULL,
    is_mandatory boolean NOT NULL,
    is_adaptable boolean NOT NULL,
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    owner_employee_id bigint NOT NULL,
    document_id bigint,
    CONSTRAINT prompt_rule_pkey PRIMARY KEY (prompt_rule_id)
);

CREATE TABLE hartland."lifecycle_rule" (
    lifecycle_rule_id bigint NOT NULL,
    phase text NOT NULL CHECK (phase IN ('potential', 'occasional', 'regular', 'vip', 'lost')),
    rule_kind text NOT NULL CHECK (rule_kind IN ('contact_frequency', 'concessions', 'listing_sequence')),
    parameters text NOT NULL,
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    document_id bigint,
    CONSTRAINT lifecycle_rule_pkey PRIMARY KEY (lifecycle_rule_id)
);

CREATE TABLE hartland."assignment" (
    assignment_id bigint NOT NULL,
    employee_id bigint NOT NULL,
    kind text NOT NULL CHECK (kind IN ('rep_area', 'area_manager_region', 'kam_customer', 'pm_line', 'dispatcher_dc')),
    area_id bigint,
    region_id bigint,
    customer_id bigint,
    product_line_id bigint,
    site_id bigint,
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    CONSTRAINT assignment_pkey PRIMARY KEY (assignment_id)
);

CREATE TABLE hartland."campaign" (
    campaign_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    product_line_id bigint NOT NULL,
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    has_tv boolean NOT NULL,
    has_outdoor boolean NOT NULL,
    has_digital boolean NOT NULL,
    has_instore boolean NOT NULL,
    budget numeric(14,2) NOT NULL,
    owner_employee_id bigint NOT NULL,
    document_id bigint,
    CONSTRAINT campaign_pkey PRIMARY KEY (campaign_id),
    CONSTRAINT campaign_code_key UNIQUE (code)
);

CREATE TABLE hartland."promotion" (
    promotion_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    campaign_id bigint,
    goal text NOT NULL,
    target_product_line_id bigint NOT NULL,
    target_sku_id bigint,
    target_uplift_pct numeric(6,2) NOT NULL,
    target_period_weeks integer NOT NULL,
    estimated_budget numeric(14,2) NOT NULL,
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    mechanic text NOT NULL CHECK (mechanic IN ('price_off', 'conditional_price_off', 'free_goods_same', 'free_goods_other')),
    discount_pct numeric(5,2),
    condition_sku_id bigint,
    condition_qty numeric(12,3),
    reward_sku_id bigint,
    reward_qty numeric(12,3),
    is_mandatory boolean NOT NULL,
    is_pre_stocking boolean NOT NULL,
    owner_employee_id bigint NOT NULL,
    status text NOT NULL CHECK (status IN ('draft', 'approved', 'running', 'closed')),
    document_id bigint,
    CONSTRAINT promotion_pkey PRIMARY KEY (promotion_id),
    CONSTRAINT promotion_code_key UNIQUE (code)
);

CREATE TABLE hartland."promotion_eligibility" (
    promotion_eligibility_id bigint NOT NULL,
    promotion_id bigint NOT NULL,
    scope_kind text NOT NULL CHECK (scope_kind IN ('channel', 'chain', 'region', 'store_class', 'phase')),
    scope_value text NOT NULL,
    CONSTRAINT promotion_eligibility_pkey PRIMARY KEY (promotion_eligibility_id)
);

CREATE TABLE hartland."promotion_exclusion" (
    promotion_id bigint NOT NULL,
    excluded_promotion_id bigint NOT NULL,
    CONSTRAINT promotion_exclusion_pkey PRIMARY KEY (promotion_id, excluded_promotion_id)
);

CREATE TABLE hartland."seasonal_exclusion" (
    product_line_id bigint NOT NULL,
    month_of_year integer NOT NULL,
    CONSTRAINT seasonal_exclusion_pkey PRIMARY KEY (product_line_id, month_of_year)
);

CREATE TABLE hartland."pos_material" (
    pos_material_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    kind text NOT NULL CHECK (kind IN ('giveaway', 'asset')),
    unit_cost numeric(14,2) NOT NULL,
    product_line_id bigint,
    CONSTRAINT pos_material_pkey PRIMARY KEY (pos_material_id),
    CONSTRAINT pos_material_code_key UNIQUE (code)
);

CREATE TABLE hartland."pos_asset" (
    pos_asset_id bigint NOT NULL,
    pos_material_id bigint NOT NULL,
    asset_no text NOT NULL,
    acquired_on date NOT NULL,
    cost numeric(14,2) NOT NULL,
    region_id bigint NOT NULL,
    condition text NOT NULL CHECK (condition IN ('new', 'good', 'worn', 'damaged')),
    written_off_on date,
    CONSTRAINT pos_asset_pkey PRIMARY KEY (pos_asset_id),
    CONSTRAINT pos_asset_asset_no_key UNIQUE (asset_no)
);

CREATE TABLE hartland."tourplan" (
    tourplan_id bigint NOT NULL,
    employee_id bigint NOT NULL,
    store_id bigint NOT NULL,
    customer_id bigint,
    cycle_weeks integer NOT NULL,
    weekday integer NOT NULL,
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    CONSTRAINT tourplan_pkey PRIMARY KEY (tourplan_id)
);

CREATE TABLE hartland."carrier" (
    carrier_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    dc_site_id bigint,
    rate_base numeric(14,2) NOT NULL,
    rate_per_km numeric(14,2) NOT NULL,
    rate_per_stop numeric(14,2) NOT NULL,
    CONSTRAINT carrier_pkey PRIMARY KEY (carrier_id),
    CONSTRAINT carrier_code_key UNIQUE (code)
);

CREATE TABLE hartland."vehicle" (
    vehicle_id bigint NOT NULL,
    carrier_id bigint NOT NULL,
    plate text NOT NULL,
    vehicle_class text NOT NULL CHECK (vehicle_class IN ('van', 'truck_7_5t', 'truck_12t')),
    capacity_cases integer NOT NULL,
    capacity_kg integer NOT NULL,
    CONSTRAINT vehicle_pkey PRIMARY KEY (vehicle_id),
    CONSTRAINT vehicle_plate_key UNIQUE (plate)
);

CREATE TABLE hartland."supplier_terms" (
    supplier_entity_id bigint NOT NULL,
    sku_id bigint NOT NULL,
    valid_from date NOT NULL,
    valid_to date NOT NULL,
    lead_time_days integer NOT NULL,
    min_lot_cases integer NOT NULL,
    reliability_pct numeric(5,2) NOT NULL,
    sourcing_share numeric(4,3) NOT NULL,
    CONSTRAINT supplier_terms_pkey PRIMARY KEY (supplier_entity_id, sku_id, valid_from)
);

CREATE TABLE hartland."supplier" (
    supplier_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    kind text NOT NULL CHECK (kind IN ('factory', 'carrier', 'dc_operator', 'agency', 'admin')),
    legal_entity_id bigint,
    CONSTRAINT supplier_pkey PRIMARY KEY (supplier_id),
    CONSTRAINT supplier_code_key UNIQUE (code)
);

CREATE TABLE hartland."gl_account" (
    gl_account_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    kind text NOT NULL CHECK (kind IN ('asset', 'liability', 'revenue', 'revenue_deduction', 'expense')),
    pl_line text CHECK (pl_line IN ('gross_revenue', 'discount_volume', 'discount_cross_sell', 'discount_agreed', 'discount_individual', 'discount_promotion', 'free_goods_value', 'cogs', 'delivery_cost', 'warehouse_cost', 'marketing_cost', 'admin_cost', 'financing_cost')),
    vat_rate numeric(5,2),
    CONSTRAINT gl_account_pkey PRIMARY KEY (gl_account_id),
    CONSTRAINT gl_account_code_key UNIQUE (code)
);

CREATE TABLE hartland."asset_register" (
    asset_register_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    cost_centre_id bigint NOT NULL,
    acquired_on date NOT NULL,
    cost numeric(14,2) NOT NULL,
    useful_life_months integer NOT NULL,
    CONSTRAINT asset_register_pkey PRIMARY KEY (asset_register_id),
    CONSTRAINT asset_register_code_key UNIQUE (code)
);

CREATE TABLE hartland."menu_item" (
    menu_item_id bigint NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    price_gross numeric(14,2) NOT NULL,
    vat_rate numeric(5,2) NOT NULL,
    consumes_sku_id bigint,
    consumes_qty_g numeric(8,1),
    CONSTRAINT menu_item_pkey PRIMARY KEY (menu_item_id),
    CONSTRAINT menu_item_code_key UNIQUE (code)
);

CREATE TABLE hartland."visit_plan" (
    visit_plan_id bigint NOT NULL,
    tourplan_id bigint NOT NULL,
    planned_day date NOT NULL,
    employee_id bigint NOT NULL,
    store_id bigint NOT NULL,
    CONSTRAINT visit_plan_pkey PRIMARY KEY (visit_plan_id)
);

CREATE TABLE hartland."visit" (
    visit_id bigint NOT NULL,
    visit_plan_id bigint,
    employee_id bigint NOT NULL,
    store_id bigint NOT NULL,
    customer_id bigint,
    day date NOT NULL,
    time_in timestamptz,
    time_out timestamptz,
    kind text NOT NULL CHECK (kind IN ('sales', 'merchandising', 'acquisition')),
    outcome text NOT NULL CHECK (outcome IN ('order', 'no_order', 'closed', 'refused', 'not_found')),
    note text,
    recorded boolean NOT NULL,
    CONSTRAINT visit_pkey PRIMARY KEY (visit_id)
);

CREATE TABLE hartland."visit_observation" (
    visit_id bigint NOT NULL,
    product_line_id bigint NOT NULL,
    facings integer NOT NULL,
    shelf_share_pct numeric(5,2) NOT NULL,
    out_of_stock boolean NOT NULL,
    secondary_placement boolean NOT NULL,
    promo_compliant boolean,
    competitor_facings integer NOT NULL,
    extra jsonb,
    CONSTRAINT visit_observation_pkey PRIMARY KEY (visit_id, product_line_id)
);

CREATE TABLE hartland."competitor_sighting" (
    competitor_sighting_id bigint NOT NULL,
    visit_id bigint NOT NULL,
    competitor_id bigint NOT NULL,
    competitor_product_id bigint,
    activity_kind text NOT NULL CHECK (activity_kind IN ('promotion', 'listing', 'display', 'price_cut')),
    price_seen numeric(14,2),
    description text,
    confirmed boolean NOT NULL,
    CONSTRAINT competitor_sighting_pkey PRIMARY KEY (competitor_sighting_id)
);

CREATE TABLE hartland."pos_loan" (
    pos_loan_id bigint NOT NULL,
    pos_asset_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    store_id bigint,
    lent_on date NOT NULL,
    returned_on date,
    placed_by_employee_id bigint NOT NULL,
    approved_by_employee_id bigint NOT NULL,
    condition_on_return text CHECK (condition_on_return IN ('new', 'good', 'worn', 'damaged')),
    CONSTRAINT pos_loan_pkey PRIMARY KEY (pos_loan_id)
);

CREATE TABLE hartland."pos_handout" (
    pos_handout_id bigint NOT NULL,
    visit_id bigint NOT NULL,
    pos_material_id bigint NOT NULL,
    qty integer NOT NULL,
    cost numeric(14,2) NOT NULL,
    CONSTRAINT pos_handout_pkey PRIMARY KEY (pos_handout_id)
);





CREATE TABLE hartland."sales_order" (
    sales_order_id bigint NOT NULL,
    order_no text NOT NULL,
    customer_id bigint NOT NULL,
    delivery_point_id bigint NOT NULL,
    channel text NOT NULL CHECK (channel IN ('big_retail', 'small_retail', 'gas_ka', 'own_shops', 'web', 'vending', 'horeca')),
    ordered_on date NOT NULL,
    requested_on date NOT NULL,
    source text NOT NULL CHECK (source IN ('visit', 'phone', 'portal', 'edi', 'web', 'replenishment')),
    taken_by_employee_id bigint,
    visit_id bigint,
    status text NOT NULL CHECK (status IN ('open', 'held', 'released', 'shipped', 'invoiced', 'cancelled')),
    hold_reason text CHECK (hold_reason IN ('credit_limit', 'overdue')),
    dc_site_id bigint NOT NULL,
    CONSTRAINT sales_order_pkey PRIMARY KEY (sales_order_id),
    CONSTRAINT sales_order_order_no_key UNIQUE (order_no)
);

CREATE TABLE hartland."sales_order_line" (
    sales_order_line_id bigint NOT NULL,
    sales_order_id bigint NOT NULL,
    line_no integer NOT NULL,
    sku_id bigint NOT NULL,
    qty_cases numeric(12,3) NOT NULL,
    qty_pieces numeric(12,3) NOT NULL,
    list_price_case numeric(14,2) NOT NULL,
    discount_total_case numeric(14,2) NOT NULL,
    discount_total numeric(14,2) NOT NULL,
    invoice_price_case numeric(14,2) NOT NULL,
    is_free_goods boolean NOT NULL,
    purchase_price_case numeric(14,2) NOT NULL,
    inbound_cost_case numeric(14,2) NOT NULL,
    warehouse_cost_case numeric(14,2),
    delivery_cost_case numeric(14,2),
    marketing_cost_case numeric(14,2),
    vat_rate numeric(5,2) NOT NULL,
    CONSTRAINT sales_order_line_pkey PRIMARY KEY (sales_order_line_id),
    CONSTRAINT sales_order_line_sales_order_id_line_no_key UNIQUE (sales_order_id, line_no)
);

CREATE TABLE hartland."sales_order_line_discount" (
    sales_order_line_id bigint NOT NULL,
    seq integer NOT NULL,
    kind text NOT NULL CHECK (kind IN ('volume', 'cross_sell', 'agreed', 'individual', 'promotion', 'free_goods', 'retro')),
    code text NOT NULL,
    promotion_id bigint,
    price_agreement_id bigint,
    pct numeric(5,2),
    amount_case numeric(14,2) NOT NULL,
    amount_line numeric(14,2) NOT NULL,
    budget text NOT NULL CHECK (budget IN ('sales', 'marketing')),
    CONSTRAINT sales_order_line_discount_pkey PRIMARY KEY (sales_order_line_id, seq)
);

CREATE TABLE hartland."purchase_order" (
    purchase_order_id bigint NOT NULL,
    po_no text NOT NULL,
    supplier_entity_id bigint NOT NULL,
    dc_site_id bigint NOT NULL,
    ordered_on date NOT NULL,
    requested_on date NOT NULL,
    status text NOT NULL CHECK (status IN ('open', 'confirmed', 'received', 'cancelled')),
    raised_by text NOT NULL CHECK (raised_by IN ('buyer', 'agent')),
    CONSTRAINT purchase_order_pkey PRIMARY KEY (purchase_order_id),
    CONSTRAINT purchase_order_po_no_key UNIQUE (po_no)
);

CREATE TABLE hartland."purchase_order_line" (
    purchase_order_line_id bigint NOT NULL,
    purchase_order_id bigint NOT NULL,
    sku_id bigint NOT NULL,
    qty_cases numeric(12,3) NOT NULL,
    purchase_price_case numeric(14,2) NOT NULL,
    CONSTRAINT purchase_order_line_pkey PRIMARY KEY (purchase_order_line_id)
);

CREATE TABLE hartland."inbound_transport" (
    inbound_transport_id bigint NOT NULL,
    carrier_id bigint NOT NULL,
    from_site_id bigint NOT NULL,
    to_site_id bigint NOT NULL,
    day date NOT NULL,
    cost numeric(14,2) NOT NULL,
    CONSTRAINT inbound_transport_pkey PRIMARY KEY (inbound_transport_id)
);

CREATE TABLE hartland."goods_receipt" (
    goods_receipt_id bigint NOT NULL,
    purchase_order_id bigint NOT NULL,
    dc_site_id bigint NOT NULL,
    received_on date NOT NULL,
    inbound_transport_id bigint,
    CONSTRAINT goods_receipt_pkey PRIMARY KEY (goods_receipt_id)
);

CREATE TABLE hartland."goods_receipt_line" (
    goods_receipt_line_id bigint NOT NULL,
    goods_receipt_id bigint NOT NULL,
    sku_id bigint NOT NULL,
    qty_cases numeric(12,3) NOT NULL,
    batch text NOT NULL,
    best_before date NOT NULL,
    CONSTRAINT goods_receipt_line_pkey PRIMARY KEY (goods_receipt_line_id)
);

CREATE TABLE hartland."stock_day" (
    sku_id bigint NOT NULL,
    dc_site_id bigint NOT NULL,
    day date NOT NULL,
    on_hand_cases numeric(12,3) NOT NULL,
    reserved_cases numeric(12,3) NOT NULL,
    in_transit_cases numeric(12,3) NOT NULL,
    days_cover numeric(7,1),
    below_min boolean NOT NULL,
    above_max boolean NOT NULL,
    CONSTRAINT stock_day_pkey PRIMARY KEY (sku_id, dc_site_id, day)
);

CREATE TABLE hartland."stock_movement" (
    stock_movement_id bigint NOT NULL,
    sku_id bigint NOT NULL,
    dc_site_id bigint NOT NULL,
    day date NOT NULL,
    kind text NOT NULL CHECK (kind IN ('receipt', 'pick', 'transfer', 'write_off', 'return_in')),
    qty_cases numeric(12,3) NOT NULL,
    ref_table text,
    ref_id bigint,
    CONSTRAINT stock_movement_pkey PRIMARY KEY (stock_movement_id)
);

CREATE TABLE hartland."stockout" (
    stockout_id bigint NOT NULL,
    sku_id bigint NOT NULL,
    dc_site_id bigint NOT NULL,
    from_day date NOT NULL,
    to_day date,
    lost_order_lines integer NOT NULL,
    CONSTRAINT stockout_pkey PRIMARY KEY (stockout_id)
);

CREATE TABLE hartland."shipment" (
    shipment_id bigint NOT NULL,
    sales_order_id bigint NOT NULL,
    dc_site_id bigint NOT NULL,
    delivery_point_id bigint NOT NULL,
    planned_day date NOT NULL,
    cases numeric(12,3) NOT NULL,
    weight_kg numeric(10,1) NOT NULL,
    status text NOT NULL CHECK (status IN ('planned', 'loaded', 'delivered', 'partial', 'failed', 'rescheduled')),
    delivered_at timestamptz,
    otif boolean,
    CONSTRAINT shipment_pkey PRIMARY KEY (shipment_id)
);

CREATE TABLE hartland."route" (
    route_id bigint NOT NULL,
    dc_site_id bigint NOT NULL,
    day date NOT NULL,
    carrier_id bigint NOT NULL,
    vehicle_id bigint,
    version integer NOT NULL,
    superseded_by_route_id bigint,
    planned_departure timestamptz NOT NULL,
    planned_km numeric(8,1) NOT NULL,
    planned_stops integer NOT NULL,
    planned_cost numeric(14,2) NOT NULL,
    actual_km numeric(8,1),
    actual_cost numeric(14,2),
    planner text NOT NULL CHECK (planner IN ('heuristic', 'timefold')),
    status text NOT NULL CHECK (status IN ('planned', 'running', 'done', 'superseded')),
    CONSTRAINT route_pkey PRIMARY KEY (route_id)
);

CREATE TABLE hartland."route_stop" (
    route_stop_id bigint NOT NULL,
    route_id bigint NOT NULL,
    seq integer NOT NULL,
    shipment_id bigint NOT NULL,
    delivery_point_id bigint NOT NULL,
    planned_arrival timestamptz NOT NULL,
    window_from time,
    window_to time,
    actual_arrival timestamptz,
    status text NOT NULL CHECK (status IN ('planned', 'delivered', 'late', 'failed', 'moved')),
    CONSTRAINT route_stop_pkey PRIMARY KEY (route_stop_id),
    CONSTRAINT route_stop_route_id_seq_key UNIQUE (route_id, seq)
);

CREATE TABLE hartland."delivery_event" (
    delivery_event_id bigint NOT NULL,
    route_id bigint NOT NULL,
    route_stop_id bigint,
    occurred_at timestamptz NOT NULL,
    kind text NOT NULL CHECK (kind IN ('breakdown', 'late', 'no_show', 'road_closure', 'refused', 'short_picked', 'weather')),
    severity text NOT NULL CHECK (severity IN ('low', 'medium', 'high')),
    description text NOT NULL,
    reported_by text NOT NULL CHECK (reported_by IN ('driver', 'customer', 'dispatcher')),
    CONSTRAINT delivery_event_pkey PRIMARY KEY (delivery_event_id)
);

CREATE TABLE hartland."dispatch_case" (
    dispatch_case_id bigint NOT NULL,
    delivery_event_id bigint NOT NULL,
    opened_at timestamptz NOT NULL,
    closed_at timestamptz,
    dispatcher_employee_id bigint NOT NULL,
    resolution text NOT NULL CHECK (resolution IN ('reroute', 'next_day', 'swap_carrier', 'partial')),
    extra_cost numeric(14,2) NOT NULL,
    stops_moved integer NOT NULL,
    stops_slipped integer NOT NULL,
    note text,
    CONSTRAINT dispatch_case_pkey PRIMARY KEY (dispatch_case_id)
);

CREATE TABLE hartland."dc_invoice" (
    dc_invoice_id bigint NOT NULL,
    dc_site_id bigint NOT NULL,
    month date NOT NULL,
    fixed_amount numeric(14,2) NOT NULL,
    cases_handled numeric(12,3) NOT NULL,
    rate_per_case numeric(14,2) NOT NULL,
    amount numeric(14,2) NOT NULL,
    CONSTRAINT dc_invoice_pkey PRIMARY KEY (dc_invoice_id)
);

CREATE TABLE hartland."invoice" (
    invoice_id bigint NOT NULL,
    invoice_no text NOT NULL,
    kind text NOT NULL CHECK (kind IN ('invoice', 'credit_note', 'intercompany')),
    customer_id bigint,
    legal_entity_id bigint NOT NULL,
    issued_on date NOT NULL,
    due_on date NOT NULL,
    net_amount numeric(14,2) NOT NULL,
    vat_amount numeric(14,2) NOT NULL,
    gross_amount numeric(14,2) NOT NULL,
    shipment_id bigint,
    sales_order_id bigint,
    status text NOT NULL CHECK (status IN ('open', 'paid', 'partly_paid', 'overdue', 'written_off')),
    CONSTRAINT invoice_pkey PRIMARY KEY (invoice_id),
    CONSTRAINT invoice_invoice_no_key UNIQUE (invoice_no)
);

CREATE TABLE hartland."invoice_line" (
    invoice_line_id bigint NOT NULL,
    invoice_id bigint NOT NULL,
    sales_order_line_id bigint,
    qty_cases numeric(12,3) NOT NULL,
    net_amount numeric(14,2) NOT NULL,
    vat_rate numeric(5,2) NOT NULL,
    vat_amount numeric(14,2) NOT NULL,
    credit_reason text,
    CONSTRAINT invoice_line_pkey PRIMARY KEY (invoice_line_id)
);

CREATE TABLE hartland."payment" (
    payment_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    received_on date NOT NULL,
    amount numeric(14,2) NOT NULL,
    method text NOT NULL CHECK (method IN ('transfer', 'card', 'prepaid', 'cash')),
    CONSTRAINT payment_pkey PRIMARY KEY (payment_id)
);

CREATE TABLE hartland."payment_allocation" (
    payment_id bigint NOT NULL,
    invoice_id bigint NOT NULL,
    amount numeric(14,2) NOT NULL,
    CONSTRAINT payment_allocation_pkey PRIMARY KEY (payment_id, invoice_id)
);

CREATE TABLE hartland."dunning" (
    dunning_id bigint NOT NULL,
    invoice_id bigint NOT NULL,
    level integer NOT NULL,
    sent_on date NOT NULL,
    CONSTRAINT dunning_pkey PRIMARY KEY (dunning_id)
);

CREATE TABLE hartland."return" (
    return_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    sales_order_line_id bigint NOT NULL,
    returned_on date NOT NULL,
    qty_cases numeric(12,3) NOT NULL,
    reason text NOT NULL CHECK (reason IN ('damaged', 'expired', 'wrong')),
    credit_invoice_id bigint,
    CONSTRAINT return_pkey PRIMARY KEY (return_id)
);

CREATE TABLE hartland."ap_invoice" (
    ap_invoice_id bigint NOT NULL,
    supplier_id bigint NOT NULL,
    issued_on date NOT NULL,
    due_on date NOT NULL,
    net_amount numeric(14,2) NOT NULL,
    vat_amount numeric(14,2) NOT NULL,
    ref_kind text NOT NULL CHECK (ref_kind IN ('purchase_order', 'route_batch', 'dc_invoice', 'campaign_cost', 'admin')),
    ref_id bigint,
    paid_on date,
    CONSTRAINT ap_invoice_pkey PRIMARY KEY (ap_invoice_id)
);

CREATE TABLE hartland."campaign_cost" (
    campaign_cost_id bigint NOT NULL,
    campaign_id bigint NOT NULL,
    month date NOT NULL,
    media text NOT NULL CHECK (media IN ('tv', 'outdoor', 'digital', 'instore', 'agency')),
    amount numeric(14,2) NOT NULL,
    ap_invoice_id bigint,
    CONSTRAINT campaign_cost_pkey PRIMARY KEY (campaign_cost_id)
);

CREATE TABLE hartland."rep_prompt" (
    rep_prompt_id bigint NOT NULL,
    employee_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    visit_id bigint,
    generated_on date NOT NULL,
    kind text NOT NULL CHECK (kind IN ('mandatory_promotion', 'unsupplied_items', 'pos_placement', 'competitor_response', 'ai_tip', 'debt')),
    prompt_rule_id bigint,
    priority integer NOT NULL,
    payload text NOT NULL,
    explanation text NOT NULL,
    outcome text NOT NULL CHECK (outcome IN ('successful', 'unsuccessful', 'not_discussed', 'rejected', 'open')),
    outcome_reason text,
    classified_on date,
    generated_by text NOT NULL CHECK (generated_by IN ('rules', 'agent')),
    CONSTRAINT rep_prompt_pkey PRIMARY KEY (rep_prompt_id)
);

CREATE TABLE hartland."shop_receipt" (
    shop_receipt_id bigint NOT NULL,
    site_id bigint NOT NULL,
    at timestamptz NOT NULL,
    register_no integer NOT NULL,
    gross_amount numeric(14,2) NOT NULL,
    payment_method text NOT NULL CHECK (payment_method IN ('transfer', 'card', 'prepaid', 'cash')),
    CONSTRAINT shop_receipt_pkey PRIMARY KEY (shop_receipt_id)
);

CREATE TABLE hartland."shop_receipt_line" (
    shop_receipt_line_id bigint NOT NULL,
    shop_receipt_id bigint NOT NULL,
    sku_id bigint,
    menu_item_id bigint,
    qty numeric(12,3) NOT NULL,
    unit_price_gross numeric(14,2) NOT NULL,
    vat_rate numeric(5,2) NOT NULL,
    CONSTRAINT shop_receipt_line_pkey PRIMARY KEY (shop_receipt_line_id)
);

CREATE TABLE hartland."complaint" (
    complaint_id bigint NOT NULL,
    code text NOT NULL,
    customer_id bigint NOT NULL,
    document_id bigint,
    received_on date NOT NULL,
    kind text NOT NULL CHECK (kind IN ('quality', 'delivery', 'service', 'price', 'other')),
    sku_id bigint,
    sales_order_id bigint,
    invoice_id bigint,
    shipment_id bigint,
    severity text NOT NULL CHECK (severity IN ('low', 'medium', 'high')),
    status text NOT NULL CHECK (status IN ('open', 'acknowledged', 'resolved', 'rejected')),
    resolution text,
    resolved_on date,
    owner_employee_id bigint,
    source text NOT NULL CHECK (source IN ('generated', 'pipeline')),
    CONSTRAINT complaint_pkey PRIMARY KEY (complaint_id),
    CONSTRAINT complaint_code_key UNIQUE (code)
);

CREATE TABLE hartland."return_request_hdr" (
    rr_request_number bigint NOT NULL,
    rr_customer_sk bigint NOT NULL,
    rr_order_number bigint NOT NULL,
    rr_channel text NOT NULL,
    rr_requested_date date NOT NULL,
    document_id bigint,
    source text NOT NULL CHECK (source IN ('generated', 'pipeline')),
    CONSTRAINT return_request_hdr_pkey PRIMARY KEY (rr_request_number)
);

CREATE TABLE hartland."return_request_line" (
    rl_line_id bigint NOT NULL,
    rl_request_number bigint NOT NULL,
    rl_line_no integer NOT NULL,
    rl_item_sk bigint NOT NULL,
    rl_quantity integer NOT NULL,
    rl_unit_price numeric(12,2) NOT NULL,
    rl_reason text NOT NULL CHECK (rl_reason IN ('damaged', 'did_not_arrive', 'wrong_size', 'other')),
    rl_requested_resolution text NOT NULL CHECK (rl_requested_resolution IN ('refund', 'exchange', 'replacement')),
    rl_requested_variant_sk bigint,
    rl_state text NOT NULL CHECK (rl_state IN ('received', 'rejected', 'settling', 'awaiting_goods', 'goods_received', 'not_returned', 'closed')),
    rl_way text,
    rl_customer_sk bigint NOT NULL,
    CONSTRAINT return_request_line_pkey PRIMARY KEY (rl_line_id)
);





\copy hartland."legal_entity" ("legal_entity_id", "code", "name", "ico", "role") FROM 'data/legal_entity.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."kraj" ("kraj_id", "code", "name") FROM 'data/kraj.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."okres" ("okres_id", "code", "name", "kraj_id", "parent_okres_id", "affluence_index", "population") FROM 'data/okres.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."site" ("site_id", "code", "kind", "legal_entity_id", "name", "town", "okres_id", "lat", "lon") FROM 'data/site.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."calendar" ("day", "year", "quarter", "month", "week", "iso_year", "weekday", "weekday_cs", "is_working_day", "holiday_cs", "season") FROM 'data/calendar.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."cost_centre" ("cost_centre_id", "code", "name", "unit", "site_id") FROM 'data/cost_centre.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."org_unit" ("org_unit_id", "code", "name", "parent_org_unit_id", "cost_centre_id") FROM 'data/org_unit.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."employee" ("employee_id", "code", "first_name", "last_name", "org_unit_id", "role", "manager_employee_id", "hired_on", "left_on") FROM 'data/employee.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."region" ("region_id", "code", "name", "area_manager_employee_id") FROM 'data/region.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."area" ("area_id", "code", "name", "region_id") FROM 'data/area.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."area_okres" ("area_id", "okres_id") FROM 'data/area_okres.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."weather_daily" ("region_id", "day", "temp_mean_c", "precip_mm", "snow", "severe") FROM 'data/weather_daily.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."chain" ("chain_id", "code", "name", "kind", "is_key_account") FROM 'data/chain.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."store" ("store_id", "osm_id", "name", "brand", "chain_id", "store_class", "size_class", "street_type", "weekly_hours", "sunday_open", "lat", "lon", "street", "town", "postcode", "okres_id", "area_id", "opened_on", "closed_on") FROM 'data/store.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."customer" ("customer_id", "code", "name", "channel", "sub_channel", "chain_id", "store_id", "okres_id", "legal_form", "vat_id", "payment_terms_days", "credit_limit", "price_list_channel", "since", "until", "status") FROM 'data/customer.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."document" ("document_id", "code", "family", "received_at", "channel", "sender_name", "sender_email", "sender_customer_id", "format", "path", "sha256", "language") FROM 'data/document.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."delivery_point" ("delivery_point_id", "customer_id", "store_id", "name", "street", "town", "postcode", "okres_id", "lat", "lon", "dc_site_id", "time_window_from", "time_window_to", "unloading_minutes") FROM 'data/delivery_point.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."lifecycle_phase" ("lifecycle_phase_id", "customer_id", "phase", "valid_from", "valid_to", "reason") FROM 'data/lifecycle_phase.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."competitor" ("competitor_id", "code", "name", "business") FROM 'data/competitor.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."business" ("business_id", "code", "name") FROM 'data/business.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."brand" ("brand_id", "business_id", "code", "name") FROM 'data/brand.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."product_line" ("product_line_id", "brand_id", "code", "name", "is_premium", "is_professional", "max_agreed_discount_pct") FROM 'data/product_line.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."product" ("product_id", "product_line_id", "code", "name") FROM 'data/product.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."competitor_product" ("competitor_product_id", "competitor_id", "code", "name", "equivalent_product_id", "strengths", "weaknesses", "typical_price") FROM 'data/competitor_product.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."sku" ("sku_id", "sku_code", "product_id", "name", "pack_format", "net_weight_g", "units_per_case", "case_weight_kg", "shelf_life_days", "vat_rate", "importance", "is_professional", "launched_on", "delisted_on", "launch_document_id", "delist_document_id") FROM 'data/sku.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."channel_listing" ("channel_listing_id", "channel", "chain_id", "sku_id", "valid_from", "valid_to", "listing_sequence") FROM 'data/channel_listing.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."standard_price_list" ("standard_price_list_id", "code", "valid_from", "valid_to", "issued_by_employee_id", "document_id") FROM 'data/standard_price_list.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."standard_price" ("standard_price_list_id", "sku_id", "price_case", "price_piece", "purchase_price_case") FROM 'data/standard_price.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."channel_price_list" ("channel_price_list_id", "channel", "valid_from", "valid_to", "factor", "document_id") FROM 'data/channel_price_list.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."channel_price" ("channel_price_list_id", "sku_id", "price_case", "price_piece", "is_override") FROM 'data/channel_price.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."customer_condition" ("customer_id", "month", "prev_month_net_revenue", "volume_tier", "volume_pct", "prev_month_lines_bought", "both_brands", "cross_sell_tier", "cross_sell_pct") FROM 'data/customer_condition.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."price_agreement" ("price_agreement_id", "code", "customer_id", "sku_id", "product_line_id", "kind", "discount_pct", "price_case", "valid_from", "valid_to", "agreed_by_employee_id", "budget_charge") FROM 'data/price_agreement.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."discount_budget" ("employee_id", "quarter", "budget_amount", "used_amount") FROM 'data/discount_budget.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."sales_plan" ("sales_plan_id", "month", "channel", "product_line_id", "customer_id", "area_id", "planned_cases", "planned_net_revenue", "version") FROM 'data/sales_plan.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."supply_plan" ("month", "sku_id", "dc_site_id", "planned_cases") FROM 'data/supply_plan.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."stock_policy" ("stock_policy_id", "sku_id", "dc_site_id", "min_days_cover", "max_days_cover", "valid_from", "valid_to") FROM 'data/stock_policy.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."prompt_rule" ("prompt_rule_id", "code", "kind", "parameters", "priority", "is_mandatory", "is_adaptable", "valid_from", "valid_to", "owner_employee_id", "document_id") FROM 'data/prompt_rule.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."lifecycle_rule" ("lifecycle_rule_id", "phase", "rule_kind", "parameters", "valid_from", "valid_to", "document_id") FROM 'data/lifecycle_rule.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."assignment" ("assignment_id", "employee_id", "kind", "area_id", "region_id", "customer_id", "product_line_id", "site_id", "valid_from", "valid_to") FROM 'data/assignment.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."campaign" ("campaign_id", "code", "name", "product_line_id", "valid_from", "valid_to", "has_tv", "has_outdoor", "has_digital", "has_instore", "budget", "owner_employee_id", "document_id") FROM 'data/campaign.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."promotion" ("promotion_id", "code", "name", "campaign_id", "goal", "target_product_line_id", "target_sku_id", "target_uplift_pct", "target_period_weeks", "estimated_budget", "valid_from", "valid_to", "mechanic", "discount_pct", "condition_sku_id", "condition_qty", "reward_sku_id", "reward_qty", "is_mandatory", "is_pre_stocking", "owner_employee_id", "status", "document_id") FROM 'data/promotion.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."promotion_eligibility" ("promotion_eligibility_id", "promotion_id", "scope_kind", "scope_value") FROM 'data/promotion_eligibility.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."promotion_exclusion" ("promotion_id", "excluded_promotion_id") FROM 'data/promotion_exclusion.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."seasonal_exclusion" ("product_line_id", "month_of_year") FROM 'data/seasonal_exclusion.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."pos_material" ("pos_material_id", "code", "name", "kind", "unit_cost", "product_line_id") FROM 'data/pos_material.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."pos_asset" ("pos_asset_id", "pos_material_id", "asset_no", "acquired_on", "cost", "region_id", "condition", "written_off_on") FROM 'data/pos_asset.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."tourplan" ("tourplan_id", "employee_id", "store_id", "customer_id", "cycle_weeks", "weekday", "valid_from", "valid_to") FROM 'data/tourplan.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."carrier" ("carrier_id", "code", "name", "dc_site_id", "rate_base", "rate_per_km", "rate_per_stop") FROM 'data/carrier.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."vehicle" ("vehicle_id", "carrier_id", "plate", "vehicle_class", "capacity_cases", "capacity_kg") FROM 'data/vehicle.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."supplier_terms" ("supplier_entity_id", "sku_id", "valid_from", "valid_to", "lead_time_days", "min_lot_cases", "reliability_pct", "sourcing_share") FROM 'data/supplier_terms.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."supplier" ("supplier_id", "code", "name", "kind", "legal_entity_id") FROM 'data/supplier.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."gl_account" ("gl_account_id", "code", "name", "kind", "pl_line", "vat_rate") FROM 'data/gl_account.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."asset_register" ("asset_register_id", "code", "name", "cost_centre_id", "acquired_on", "cost", "useful_life_months") FROM 'data/asset_register.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."menu_item" ("menu_item_id", "code", "name", "price_gross", "vat_rate", "consumes_sku_id", "consumes_qty_g") FROM 'data/menu_item.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."visit_plan" ("visit_plan_id", "tourplan_id", "planned_day", "employee_id", "store_id") FROM 'data/visit_plan.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."visit" ("visit_id", "visit_plan_id", "employee_id", "store_id", "customer_id", "day", "time_in", "time_out", "kind", "outcome", "note", "recorded") FROM 'data/visit.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."visit_observation" ("visit_id", "product_line_id", "facings", "shelf_share_pct", "out_of_stock", "secondary_placement", "promo_compliant", "competitor_facings", "extra") FROM 'data/visit_observation.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."competitor_sighting" ("competitor_sighting_id", "visit_id", "competitor_id", "competitor_product_id", "activity_kind", "price_seen", "description", "confirmed") FROM 'data/competitor_sighting.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."pos_loan" ("pos_loan_id", "pos_asset_id", "customer_id", "store_id", "lent_on", "returned_on", "placed_by_employee_id", "approved_by_employee_id", "condition_on_return") FROM 'data/pos_loan.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."pos_handout" ("pos_handout_id", "visit_id", "pos_material_id", "qty", "cost") FROM 'data/pos_handout.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."sales_order" ("sales_order_id", "order_no", "customer_id", "delivery_point_id", "channel", "ordered_on", "requested_on", "source", "taken_by_employee_id", "visit_id", "status", "hold_reason", "dc_site_id") FROM 'data/sales_order.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."sales_order_line" ("sales_order_line_id", "sales_order_id", "line_no", "sku_id", "qty_cases", "qty_pieces", "list_price_case", "discount_total_case", "discount_total", "invoice_price_case", "is_free_goods", "purchase_price_case", "inbound_cost_case", "warehouse_cost_case", "delivery_cost_case", "marketing_cost_case", "vat_rate") FROM 'data/sales_order_line.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."sales_order_line_discount" ("sales_order_line_id", "seq", "kind", "code", "promotion_id", "price_agreement_id", "pct", "amount_case", "amount_line", "budget") FROM 'data/sales_order_line_discount.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."purchase_order" ("purchase_order_id", "po_no", "supplier_entity_id", "dc_site_id", "ordered_on", "requested_on", "status", "raised_by") FROM 'data/purchase_order.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."purchase_order_line" ("purchase_order_line_id", "purchase_order_id", "sku_id", "qty_cases", "purchase_price_case") FROM 'data/purchase_order_line.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."inbound_transport" ("inbound_transport_id", "carrier_id", "from_site_id", "to_site_id", "day", "cost") FROM 'data/inbound_transport.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."goods_receipt" ("goods_receipt_id", "purchase_order_id", "dc_site_id", "received_on", "inbound_transport_id") FROM 'data/goods_receipt.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."goods_receipt_line" ("goods_receipt_line_id", "goods_receipt_id", "sku_id", "qty_cases", "batch", "best_before") FROM 'data/goods_receipt_line.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."stock_day" ("sku_id", "dc_site_id", "day", "on_hand_cases", "reserved_cases", "in_transit_cases", "days_cover", "below_min", "above_max") FROM 'data/stock_day.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."stock_movement" ("stock_movement_id", "sku_id", "dc_site_id", "day", "kind", "qty_cases", "ref_table", "ref_id") FROM 'data/stock_movement.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."stockout" ("stockout_id", "sku_id", "dc_site_id", "from_day", "to_day", "lost_order_lines") FROM 'data/stockout.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."shipment" ("shipment_id", "sales_order_id", "dc_site_id", "delivery_point_id", "planned_day", "cases", "weight_kg", "status", "delivered_at", "otif") FROM 'data/shipment.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."route" ("route_id", "dc_site_id", "day", "carrier_id", "vehicle_id", "version", "superseded_by_route_id", "planned_departure", "planned_km", "planned_stops", "planned_cost", "actual_km", "actual_cost", "planner", "status") FROM 'data/route.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."route_stop" ("route_stop_id", "route_id", "seq", "shipment_id", "delivery_point_id", "planned_arrival", "window_from", "window_to", "actual_arrival", "status") FROM 'data/route_stop.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."delivery_event" ("delivery_event_id", "route_id", "route_stop_id", "occurred_at", "kind", "severity", "description", "reported_by") FROM 'data/delivery_event.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."dispatch_case" ("dispatch_case_id", "delivery_event_id", "opened_at", "closed_at", "dispatcher_employee_id", "resolution", "extra_cost", "stops_moved", "stops_slipped", "note") FROM 'data/dispatch_case.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."dc_invoice" ("dc_invoice_id", "dc_site_id", "month", "fixed_amount", "cases_handled", "rate_per_case", "amount") FROM 'data/dc_invoice.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."invoice" ("invoice_id", "invoice_no", "kind", "customer_id", "legal_entity_id", "issued_on", "due_on", "net_amount", "vat_amount", "gross_amount", "shipment_id", "sales_order_id", "status") FROM 'data/invoice.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."invoice_line" ("invoice_line_id", "invoice_id", "sales_order_line_id", "qty_cases", "net_amount", "vat_rate", "vat_amount", "credit_reason") FROM 'data/invoice_line.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."payment" ("payment_id", "customer_id", "received_on", "amount", "method") FROM 'data/payment.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."payment_allocation" ("payment_id", "invoice_id", "amount") FROM 'data/payment_allocation.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."dunning" ("dunning_id", "invoice_id", "level", "sent_on") FROM 'data/dunning.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."return" ("return_id", "customer_id", "sales_order_line_id", "returned_on", "qty_cases", "reason", "credit_invoice_id") FROM 'data/return.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."ap_invoice" ("ap_invoice_id", "supplier_id", "issued_on", "due_on", "net_amount", "vat_amount", "ref_kind", "ref_id", "paid_on") FROM 'data/ap_invoice.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."campaign_cost" ("campaign_cost_id", "campaign_id", "month", "media", "amount", "ap_invoice_id") FROM 'data/campaign_cost.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."rep_prompt" ("rep_prompt_id", "employee_id", "customer_id", "visit_id", "generated_on", "kind", "prompt_rule_id", "priority", "payload", "explanation", "outcome", "outcome_reason", "classified_on", "generated_by") FROM 'data/rep_prompt.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."shop_receipt" ("shop_receipt_id", "site_id", "at", "register_no", "gross_amount", "payment_method") FROM 'data/shop_receipt.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."shop_receipt_line" ("shop_receipt_line_id", "shop_receipt_id", "sku_id", "menu_item_id", "qty", "unit_price_gross", "vat_rate") FROM 'data/shop_receipt_line.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."complaint" ("complaint_id", "code", "customer_id", "document_id", "received_on", "kind", "sku_id", "sales_order_id", "invoice_id", "shipment_id", "severity", "status", "resolution", "resolved_on", "owner_employee_id", "source") FROM 'data/complaint.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."return_request_hdr" ("rr_request_number", "rr_customer_sk", "rr_order_number", "rr_channel", "rr_requested_date", "document_id", "source") FROM 'data/return_request_hdr.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')
\copy hartland."return_request_line" ("rl_line_id", "rl_request_number", "rl_line_no", "rl_item_sk", "rl_quantity", "rl_unit_price", "rl_reason", "rl_requested_resolution", "rl_requested_variant_sk", "rl_state", "rl_way", "rl_customer_sk") FROM 'data/return_request_line.csv' WITH (FORMAT CSV, HEADER MATCH, ENCODING 'UTF8')

CREATE VIEW hartland.return_request AS
-- return_request — the return request with its state derived from its lines (the automation extension's view, taken
-- over with its columns and its rule; `document_id` and `source` appended): `received` while any line is received (or
-- none has arrived yet), `closed` when every line is rejected, not_returned or closed, `decided` in between. The key
-- of the return flow is the line, so the header keeps no state of its own.
SELECT
    h.rr_request_number,
    h.rr_customer_sk,
    h.rr_order_number,
    h.rr_channel,
    h.rr_requested_date,
    CASE
        WHEN COUNT(l.rl_line_id) = 0 OR BOOL_OR(l.rl_state = 'received') THEN 'received'
        WHEN BOOL_AND(l.rl_state IN ('rejected', 'not_returned', 'closed')) THEN 'closed'
        ELSE 'decided'
    END::text AS rr_state,
    h.document_id,
    h.source
FROM return_request_hdr h
LEFT JOIN return_request_line l ON l.rl_request_number = h.rr_request_number
GROUP BY h.rr_request_number;
