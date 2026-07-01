CREATE TABLE IF NOT EXISTS organizations (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    tier TEXT NOT NULL,
    region TEXT NOT NULL,
    customer_success_owner TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS resource_usage_current (
    organization_id TEXT PRIMARY KEY REFERENCES organizations(id),
    slos INTEGER NOT NULL,
    slo_units INTEGER NOT NULL,
    services INTEGER NOT NULL,
    sources INTEGER NOT NULL,
    projects INTEGER NOT NULL,
    users_count INTEGER NOT NULL,
    labels INTEGER NOT NULL,
    annotations INTEGER NOT NULL,
    service_accounts INTEGER NOT NULL,
    api_tokens INTEGER NOT NULL,
    contract_slo_unit_limit INTEGER NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS customer_resource_usage_snapshots (
    id BIGSERIAL PRIMARY KEY,
    snapshot_time TIMESTAMPTZ NOT NULL,
    organization_id TEXT NOT NULL REFERENCES organizations(id),
    slos INTEGER NOT NULL,
    slo_units INTEGER NOT NULL,
    services INTEGER NOT NULL,
    sources INTEGER NOT NULL,
    projects INTEGER NOT NULL,
    users_count INTEGER NOT NULL,
    labels INTEGER NOT NULL,
    annotations INTEGER NOT NULL,
    service_accounts INTEGER NOT NULL,
    api_tokens INTEGER NOT NULL,
    contract_slo_unit_limit INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_usage_snapshots_time ON customer_resource_usage_snapshots(snapshot_time);
CREATE INDEX IF NOT EXISTS idx_usage_snapshots_org_time ON customer_resource_usage_snapshots(organization_id, snapshot_time);
CREATE TABLE IF NOT EXISTS integration_usage (
    organization_id TEXT NOT NULL REFERENCES organizations(id),
    integration_name TEXT NOT NULL,
    active_count INTEGER NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (organization_id, integration_name)
);
CREATE TABLE IF NOT EXISTS feature_usage (
    organization_id TEXT NOT NULL REFERENCES organizations(id),
    feature_name TEXT NOT NULL,
    event_count_24h INTEGER NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (organization_id, feature_name)
);
CREATE TABLE IF NOT EXISTS collection_runs (
    id BIGSERIAL PRIMARY KEY,
    collected_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    organizations_count INTEGER NOT NULL,
    total_slo_units INTEGER NOT NULL,
    note TEXT NOT NULL
);

INSERT INTO organizations (id, name, tier, region, customer_success_owner) VALUES ('org_acme_bank','Acme Bank','Enterprise','NA','Customer Success A') ON CONFLICT (id) DO NOTHING;
INSERT INTO resource_usage_current (organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES ('org_acme_bank',142,702,37,12,12,51,284,3292,8,20,1770) ON CONFLICT (organization_id) DO NOTHING;
INSERT INTO organizations (id, name, tier, region, customer_success_owner) VALUES ('org_aurora_health','Aurora Health','Enterprise','NA','Customer Success B') ON CONFLICT (id) DO NOTHING;
INSERT INTO resource_usage_current (organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES ('org_aurora_health',173,888,52,10,15,69,411,4210,7,17,2090) ON CONFLICT (organization_id) DO NOTHING;
INSERT INTO organizations (id, name, tier, region, customer_success_owner) VALUES ('org_globex_retail','Globex Retail','Growth','EMEA','Customer Success A') ON CONFLICT (id) DO NOTHING;
INSERT INTO resource_usage_current (organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES ('org_globex_retail',119,548,28,8,10,45,237,2810,4,14,1350) ON CONFLICT (organization_id) DO NOTHING;
INSERT INTO organizations (id, name, tier, region, customer_success_owner) VALUES ('org_initech_saas','Initech SaaS','Growth','NA','Customer Success C') ON CONFLICT (id) DO NOTHING;
INSERT INTO resource_usage_current (organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES ('org_initech_saas',96,421,23,7,8,31,190,2080,3,11,980) ON CONFLICT (organization_id) DO NOTHING;
INSERT INTO organizations (id, name, tier, region, customer_success_owner) VALUES ('org_stark_industries','Stark Industries','Enterprise','APAC','Customer Success B') ON CONFLICT (id) DO NOTHING;
INSERT INTO resource_usage_current (organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES ('org_stark_industries',210,1134,67,16,21,88,600,7280,12,24,2450) ON CONFLICT (organization_id) DO NOTHING;
INSERT INTO organizations (id, name, tier, region, customer_success_owner) VALUES ('org_umbrella_cloud','Umbrella Cloud','Startup','EMEA','Customer Success C') ON CONFLICT (id) DO NOTHING;
INSERT INTO resource_usage_current (organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES ('org_umbrella_cloud',44,190,12,5,4,18,88,760,2,7,520) ON CONFLICT (organization_id) DO NOTHING;
INSERT INTO organizations (id, name, tier, region, customer_success_owner) VALUES ('org_wonka_labs','Wonka Labs','Startup','NA','Customer Success A') ON CONFLICT (id) DO NOTHING;
INSERT INTO resource_usage_current (organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES ('org_wonka_labs',58,260,16,5,5,24,104,920,2,8,620) ON CONFLICT (organization_id) DO NOTHING;
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '90 minutes','org_acme_bank',136,522,33,10,9,42,104,2392,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '90 minutes','org_aurora_health',166,703,48,8,12,60,231,3310,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '90 minutes','org_globex_retail',111,358,24,6,7,36,57,1910,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '90 minutes','org_initech_saas',90,226,19,5,5,22,10,1180,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '90 minutes','org_stark_industries',203,934,63,14,18,79,420,6380,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '90 minutes','org_umbrella_cloud',36,1,8,3,1,9,1,1,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '90 minutes','org_wonka_labs',52,50,12,3,2,15,1,20,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '85 minutes','org_acme_bank',137,532,33,10,9,43,114,2442,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '85 minutes','org_aurora_health',167,713,48,8,12,61,241,3360,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '85 minutes','org_globex_retail',112,368,24,6,7,37,67,1960,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '85 minutes','org_initech_saas',91,236,19,5,5,23,20,1230,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '85 minutes','org_stark_industries',204,944,63,14,18,80,430,6430,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '85 minutes','org_umbrella_cloud',37,1,8,3,1,10,1,1,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '85 minutes','org_wonka_labs',53,60,12,3,2,16,1,70,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '80 minutes','org_acme_bank',137,542,33,10,9,43,124,2492,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '80 minutes','org_aurora_health',167,723,48,8,12,61,251,3410,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '80 minutes','org_globex_retail',112,378,24,6,7,37,77,2010,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '80 minutes','org_initech_saas',91,246,19,5,5,23,30,1280,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '80 minutes','org_stark_industries',204,954,63,14,18,80,440,6480,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '80 minutes','org_umbrella_cloud',37,5,8,3,1,10,1,1,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '80 minutes','org_wonka_labs',53,70,12,3,2,16,1,120,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '75 minutes','org_acme_bank',137,552,34,10,9,44,134,2542,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '75 minutes','org_aurora_health',167,733,49,8,12,62,261,3460,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '75 minutes','org_globex_retail',112,388,25,6,7,38,87,2060,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '75 minutes','org_initech_saas',91,256,20,5,5,24,40,1330,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '75 minutes','org_stark_industries',204,964,64,14,18,81,450,6530,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '75 minutes','org_umbrella_cloud',37,15,9,3,1,11,1,10,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '75 minutes','org_wonka_labs',53,80,13,3,2,17,1,170,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '70 minutes','org_acme_bank',138,562,34,10,10,44,144,2592,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '70 minutes','org_aurora_health',168,743,49,8,13,62,271,3510,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '70 minutes','org_globex_retail',113,398,25,6,8,38,97,2110,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '70 minutes','org_initech_saas',92,266,20,5,6,24,50,1380,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '70 minutes','org_stark_industries',205,974,64,14,19,81,460,6580,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '70 minutes','org_umbrella_cloud',38,25,9,3,2,11,1,60,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '70 minutes','org_wonka_labs',54,90,13,3,3,17,1,220,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '65 minutes','org_acme_bank',138,572,34,11,10,45,154,2642,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '65 minutes','org_aurora_health',168,753,49,9,13,63,281,3560,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '65 minutes','org_globex_retail',113,408,25,7,8,39,107,2160,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '65 minutes','org_initech_saas',92,276,20,6,6,25,60,1430,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '65 minutes','org_stark_industries',205,984,64,15,19,82,470,6630,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '65 minutes','org_umbrella_cloud',38,35,9,4,2,12,1,110,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '65 minutes','org_wonka_labs',54,100,13,4,3,18,1,270,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '60 minutes','org_acme_bank',138,582,34,11,10,45,164,2692,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '60 minutes','org_aurora_health',168,763,49,9,13,63,291,3610,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '60 minutes','org_globex_retail',113,418,25,7,8,39,117,2210,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '60 minutes','org_initech_saas',92,286,20,6,6,25,70,1480,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '60 minutes','org_stark_industries',205,994,64,15,19,82,480,6680,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '60 minutes','org_umbrella_cloud',38,45,9,4,2,12,1,160,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '60 minutes','org_wonka_labs',54,110,13,4,3,18,1,320,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '55 minutes','org_acme_bank',139,592,35,11,10,46,174,2742,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '55 minutes','org_aurora_health',169,773,50,9,13,64,301,3660,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '55 minutes','org_globex_retail',114,428,26,7,8,40,127,2260,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '55 minutes','org_initech_saas',93,296,21,6,6,26,80,1530,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '55 minutes','org_stark_industries',206,1004,65,15,19,83,490,6730,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '55 minutes','org_umbrella_cloud',39,55,10,4,2,13,1,210,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '55 minutes','org_wonka_labs',55,120,14,4,3,19,1,370,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '50 minutes','org_acme_bank',139,602,35,11,10,46,184,2792,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '50 minutes','org_aurora_health',169,783,50,9,13,64,311,3710,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '50 minutes','org_globex_retail',114,438,26,7,8,40,137,2310,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '50 minutes','org_initech_saas',93,306,21,6,6,26,90,1580,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '50 minutes','org_stark_industries',206,1014,65,15,19,83,500,6780,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '50 minutes','org_umbrella_cloud',39,65,10,4,2,13,1,260,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '50 minutes','org_wonka_labs',55,130,14,4,3,19,4,420,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '45 minutes','org_acme_bank',139,612,35,11,11,47,194,2842,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '45 minutes','org_aurora_health',169,793,50,9,14,65,321,3760,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '45 minutes','org_globex_retail',114,448,26,7,9,41,147,2360,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '45 minutes','org_initech_saas',93,316,21,6,7,27,100,1630,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '45 minutes','org_stark_industries',206,1024,65,15,20,84,510,6830,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '45 minutes','org_umbrella_cloud',39,75,10,4,3,14,1,310,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '45 minutes','org_wonka_labs',55,140,14,4,4,20,14,470,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '40 minutes','org_acme_bank',140,622,35,11,11,47,204,2892,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '40 minutes','org_aurora_health',170,803,50,9,14,65,331,3810,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '40 minutes','org_globex_retail',115,458,26,7,9,41,157,2410,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '40 minutes','org_initech_saas',94,326,21,6,7,27,110,1680,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '40 minutes','org_stark_industries',207,1034,65,15,20,84,520,6880,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '40 minutes','org_umbrella_cloud',40,85,10,4,3,14,8,360,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '40 minutes','org_wonka_labs',56,150,14,4,4,20,24,520,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '35 minutes','org_acme_bank',140,632,36,11,11,48,214,2942,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '35 minutes','org_aurora_health',170,813,51,9,14,66,341,3860,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '35 minutes','org_globex_retail',115,468,27,7,9,42,167,2460,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '35 minutes','org_initech_saas',94,336,22,6,7,28,120,1730,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '35 minutes','org_stark_industries',207,1044,66,15,20,85,530,6930,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '35 minutes','org_umbrella_cloud',40,95,11,4,3,15,18,410,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '35 minutes','org_wonka_labs',56,160,15,4,4,21,34,570,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '30 minutes','org_acme_bank',140,642,36,12,11,48,224,2992,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '30 minutes','org_aurora_health',170,823,51,10,14,66,351,3910,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '30 minutes','org_globex_retail',115,478,27,8,9,42,177,2510,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '30 minutes','org_initech_saas',94,346,22,7,7,28,130,1780,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '30 minutes','org_stark_industries',207,1054,66,16,20,85,540,6980,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '30 minutes','org_umbrella_cloud',40,105,11,5,3,15,28,460,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '30 minutes','org_wonka_labs',56,170,15,5,4,21,44,620,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '25 minutes','org_acme_bank',141,652,36,12,11,49,234,3042,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '25 minutes','org_aurora_health',171,833,51,10,14,67,361,3960,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '25 minutes','org_globex_retail',116,488,27,8,9,43,187,2560,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '25 minutes','org_initech_saas',95,356,22,7,7,29,140,1830,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '25 minutes','org_stark_industries',208,1064,66,16,20,86,550,7030,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '25 minutes','org_umbrella_cloud',41,115,11,5,3,16,38,510,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '25 minutes','org_wonka_labs',57,180,15,5,4,22,54,670,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '20 minutes','org_acme_bank',141,662,36,12,12,49,244,3092,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '20 minutes','org_aurora_health',171,843,51,10,15,67,371,4010,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '20 minutes','org_globex_retail',116,498,27,8,10,43,197,2610,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '20 minutes','org_initech_saas',95,366,22,7,8,29,150,1880,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '20 minutes','org_stark_industries',208,1074,66,16,21,86,560,7080,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '20 minutes','org_umbrella_cloud',41,125,11,5,4,16,48,560,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '20 minutes','org_wonka_labs',57,190,15,5,5,22,64,720,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '15 minutes','org_acme_bank',141,672,37,12,12,50,254,3142,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '15 minutes','org_aurora_health',171,853,52,10,15,68,381,4060,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '15 minutes','org_globex_retail',116,508,28,8,10,44,207,2660,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '15 minutes','org_initech_saas',95,376,23,7,8,30,160,1930,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '15 minutes','org_stark_industries',208,1084,67,16,21,87,570,7130,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '15 minutes','org_umbrella_cloud',41,135,12,5,4,17,58,610,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '15 minutes','org_wonka_labs',57,200,16,5,5,23,74,770,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '10 minutes','org_acme_bank',142,682,37,12,12,50,264,3192,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '10 minutes','org_aurora_health',172,863,52,10,15,68,391,4110,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '10 minutes','org_globex_retail',117,518,28,8,10,44,217,2710,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '10 minutes','org_initech_saas',96,386,23,7,8,30,170,1980,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '10 minutes','org_stark_industries',209,1094,67,16,21,87,580,7180,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '10 minutes','org_umbrella_cloud',42,145,12,5,4,17,68,660,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '10 minutes','org_wonka_labs',58,210,16,5,5,23,84,820,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '5 minutes','org_acme_bank',142,692,37,12,12,51,274,3242,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '5 minutes','org_aurora_health',172,873,52,10,15,69,401,4160,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '5 minutes','org_globex_retail',117,528,28,8,10,45,227,2760,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '5 minutes','org_initech_saas',96,396,23,7,8,31,180,2030,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '5 minutes','org_stark_industries',209,1104,67,16,21,88,590,7230,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '5 minutes','org_umbrella_cloud',42,155,12,5,4,18,78,710,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '5 minutes','org_wonka_labs',58,220,16,5,5,24,94,870,2,8,620);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '0 minutes','org_acme_bank',142,702,37,12,12,51,284,3292,8,20,1770);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '0 minutes','org_aurora_health',172,883,52,10,15,69,411,4210,7,17,2090);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '0 minutes','org_globex_retail',117,538,28,8,10,45,237,2810,4,14,1350);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '0 minutes','org_initech_saas',96,406,23,7,8,31,190,2080,3,11,980);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '0 minutes','org_stark_industries',209,1114,67,16,21,88,600,7280,12,24,2450);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '0 minutes','org_umbrella_cloud',42,165,12,5,4,18,88,760,2,7,520);
INSERT INTO customer_resource_usage_snapshots (snapshot_time, organization_id, slos, slo_units, services, sources, projects, users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit) VALUES (NOW() - INTERVAL '0 minutes','org_wonka_labs',58,230,16,5,5,24,104,920,2,8,620);
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_acme_bank','Prometheus',4) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_acme_bank','Datadog',5) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_acme_bank','CloudWatch',6) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_acme_bank','BigQuery',4) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_acme_bank','Splunk',5) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_acme_bank','Grafana Cloud',6) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_acme_bank','Snowflake',4) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_acme_bank','SLO Management',252) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_acme_bank','Alert Policies',150) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_acme_bank','Reports',190) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_acme_bank','Annotations',230) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_acme_bank','Project Templates',270) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_acme_bank','Terraform Provider',310) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_acme_bank','Service Catalog',350) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_aurora_health','Prometheus',4) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_aurora_health','Datadog',5) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_aurora_health','CloudWatch',6) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_aurora_health','BigQuery',4) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_aurora_health','Splunk',5) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_aurora_health','Grafana Cloud',6) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_aurora_health','Snowflake',4) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_aurora_health','SLO Management',319) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_aurora_health','Alert Policies',186) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_aurora_health','Reports',226) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_aurora_health','Annotations',266) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_aurora_health','Project Templates',306) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_aurora_health','Terraform Provider',346) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_aurora_health','Service Catalog',386) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_globex_retail','Prometheus',2) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_globex_retail','Datadog',3) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_globex_retail','CloudWatch',4) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_globex_retail','BigQuery',2) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_globex_retail','Splunk',3) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_globex_retail','Grafana Cloud',4) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_globex_retail','Snowflake',2) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_globex_retail','SLO Management',223) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_globex_retail','Alert Policies',144) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_globex_retail','Reports',184) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_globex_retail','Annotations',224) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_globex_retail','Project Templates',264) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_globex_retail','Terraform Provider',304) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_globex_retail','Service Catalog',344) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_initech_saas','Prometheus',3) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_initech_saas','Datadog',4) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_initech_saas','CloudWatch',5) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_initech_saas','BigQuery',3) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_initech_saas','Splunk',4) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_initech_saas','Grafana Cloud',5) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_initech_saas','Snowflake',3) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_initech_saas','SLO Management',182) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_initech_saas','Alert Policies',126) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_initech_saas','Reports',166) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_initech_saas','Annotations',206) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_initech_saas','Project Templates',246) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_initech_saas','Terraform Provider',286) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_initech_saas','Service Catalog',326) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_stark_industries','Prometheus',5) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_stark_industries','Datadog',6) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_stark_industries','CloudWatch',7) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_stark_industries','BigQuery',5) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_stark_industries','Splunk',6) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_stark_industries','Grafana Cloud',7) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_stark_industries','Snowflake',5) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_stark_industries','SLO Management',409) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_stark_industries','Alert Policies',239) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_stark_industries','Reports',279) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_stark_industries','Annotations',319) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_stark_industries','Project Templates',359) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_stark_industries','Terraform Provider',399) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_stark_industries','Service Catalog',439) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_umbrella_cloud','Prometheus',2) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_umbrella_cloud','Datadog',3) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_umbrella_cloud','CloudWatch',4) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_umbrella_cloud','BigQuery',2) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_umbrella_cloud','Splunk',3) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_umbrella_cloud','Grafana Cloud',4) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_umbrella_cloud','Snowflake',2) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_umbrella_cloud','SLO Management',105) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_umbrella_cloud','Alert Policies',101) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_umbrella_cloud','Reports',141) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_umbrella_cloud','Annotations',181) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_umbrella_cloud','Project Templates',221) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_umbrella_cloud','Terraform Provider',261) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_umbrella_cloud','Service Catalog',301) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_wonka_labs','Prometheus',1) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_wonka_labs','Datadog',2) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_wonka_labs','CloudWatch',3) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_wonka_labs','BigQuery',1) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_wonka_labs','Splunk',2) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_wonka_labs','Grafana Cloud',3) ON CONFLICT DO NOTHING;
INSERT INTO integration_usage (organization_id, integration_name, active_count) VALUES ('org_wonka_labs','Snowflake',1) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_wonka_labs','SLO Management',136) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_wonka_labs','Alert Policies',118) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_wonka_labs','Reports',158) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_wonka_labs','Annotations',198) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_wonka_labs','Project Templates',238) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_wonka_labs','Terraform Provider',278) ON CONFLICT DO NOTHING;
INSERT INTO feature_usage (organization_id, feature_name, event_count_24h) VALUES ('org_wonka_labs','Service Catalog',318) ON CONFLICT DO NOTHING;
INSERT INTO collection_runs (organizations_count, total_slo_units, note) SELECT COUNT(*), SUM(slo_units), 'initial fake data loaded by Postgres init' FROM resource_usage_current;
