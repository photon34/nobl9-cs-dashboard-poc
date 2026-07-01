package main

import (
	"context"
	"encoding/json"
	"fmt"
	"log"
	"math/rand"
	"net/http"
	"os"
	"os/signal"
	"strconv"
	"strings"
	"time"

		"github.com/jackc/pgx/v5/pgxpool"
)

type Organization struct {
	ID     string
	Name   string
	Tier   string
	Region string
	Owner  string
}

type Usage struct {
	OrgID                string `db:"organization_id"`
	SLOs                 int    `db:"slos"`
	SLOUnits             int    `db:"slo_units"`
	Services             int    `db:"services"`
	Sources              int    `db:"sources"`
	Projects             int    `db:"projects"`
	Users                int    `db:"users_count"`
	Labels               int    `db:"labels"`
	Annotations          int    `db:"annotations"`
	ServiceAccounts      int    `db:"service_accounts"`
	APITokens            int    `db:"api_tokens"`
	ContractSLOUnitLimit int    `db:"contract_slo_unit_limit"`
}

var demoOrganizations = []Organization{
	{ID: "org_acme_bank", Name: "Acme Bank", Tier: "Enterprise", Region: "NA", Owner: "Customer Success A"},
	{ID: "org_aurora_health", Name: "Aurora Health", Tier: "Enterprise", Region: "NA", Owner: "Customer Success B"},
	{ID: "org_globex_retail", Name: "Globex Retail", Tier: "Growth", Region: "EMEA", Owner: "Customer Success A"},
	{ID: "org_initech_saas", Name: "Initech SaaS", Tier: "Growth", Region: "NA", Owner: "Customer Success C"},
	{ID: "org_stark_industries", Name: "Stark Industries", Tier: "Enterprise", Region: "APAC", Owner: "Customer Success B"},
	{ID: "org_umbrella_cloud", Name: "Umbrella Cloud", Tier: "Startup", Region: "EMEA", Owner: "Customer Success C"},
	{ID: "org_wonka_labs", Name: "Wonka Labs", Tier: "Startup", Region: "NA", Owner: "Customer Success A"},
}

var integrationNames = []string{
	"Prometheus", "Datadog", "CloudWatch", "BigQuery", "Splunk", "Grafana Cloud", "Snowflake",
}

var featureNames = []string{
	"SLO Management", "Alert Policies", "Reports", "Annotations", "Project Templates", "Terraform Provider", "Service Catalog",
}

func main() {
	log.SetFlags(log.LstdFlags | log.LUTC | log.Lshortfile)

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt)
	defer stop()

	databaseURL := env("DATABASE_URL", "postgres://nobl9:nobl9@localhost:5432/cs_dashboard?sslmode=disable")
	refreshInterval := time.Duration(envInt("REFRESH_INTERVAL_SECONDS", 30)) * time.Second
	port := env("HTTP_PORT", "8080")

	pool, err := connectWithRetry(ctx, databaseURL, 30, 2*time.Second)
	if err != nil {
		log.Fatalf("connect to database: %v", err)
	}
	defer pool.Close()

	if err := initSchema(ctx, pool); err != nil {
		log.Fatalf("initialize schema: %v", err)
	}
	if err := seedOrganizations(ctx, pool); err != nil {
		log.Fatalf("seed organizations: %v", err)
	}
	if err := seedUsageIfEmpty(ctx, pool); err != nil {
		log.Fatalf("seed usage: %v", err)
	}

	status := &Status{StartedAt: time.Now().UTC(), RefreshEvery: refreshInterval.String()}
	go serveHTTP(port, status)

	log.Printf("collector started; writing snapshots every %s", refreshInterval)
	if err := runCollection(ctx, pool, status); err != nil {
		log.Printf("initial collection failed: %v", err)
	}

	ticker := time.NewTicker(refreshInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			log.Println("collector stopped")
			return
		case <-ticker.C:
			if err := runCollection(ctx, pool, status); err != nil {
				log.Printf("collection failed: %v", err)
			}
		}
	}
}

func connectWithRetry(ctx context.Context, databaseURL string, attempts int, delay time.Duration) (*pgxpool.Pool, error) {
	var lastErr error
	for i := 1; i <= attempts; i++ {
		cfg, err := pgxpool.ParseConfig(databaseURL)
		if err != nil {
			return nil, err
		}
		cfg.MaxConns = 5
		pool, err := pgxpool.NewWithConfig(ctx, cfg)
		if err == nil {
			pingCtx, cancel := context.WithTimeout(ctx, 5*time.Second)
			err = pool.Ping(pingCtx)
			cancel()
			if err == nil {
				return pool, nil
			}
			pool.Close()
		}
		lastErr = err
		log.Printf("database not ready yet, attempt %d/%d: %v", i, attempts, err)
		select {
		case <-ctx.Done():
			return nil, ctx.Err()
		case <-time.After(delay):
		}
	}
	return nil, lastErr
}

func initSchema(ctx context.Context, pool *pgxpool.Pool) error {
	statements := []string{
		`CREATE TABLE IF NOT EXISTS organizations (
			id TEXT PRIMARY KEY,
			name TEXT NOT NULL,
			tier TEXT NOT NULL,
			region TEXT NOT NULL,
			customer_success_owner TEXT NOT NULL,
			created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
		);`,
		`CREATE TABLE IF NOT EXISTS resource_usage_current (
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
		);`,
		`CREATE TABLE IF NOT EXISTS customer_resource_usage_snapshots (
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
		);`,
		`CREATE INDEX IF NOT EXISTS idx_usage_snapshots_time ON customer_resource_usage_snapshots(snapshot_time);`,
		`CREATE INDEX IF NOT EXISTS idx_usage_snapshots_org_time ON customer_resource_usage_snapshots(organization_id, snapshot_time);`,
		`CREATE TABLE IF NOT EXISTS integration_usage (
			organization_id TEXT NOT NULL REFERENCES organizations(id),
			integration_name TEXT NOT NULL,
			active_count INTEGER NOT NULL,
			updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
			PRIMARY KEY (organization_id, integration_name)
		);`,
		`CREATE TABLE IF NOT EXISTS feature_usage (
			organization_id TEXT NOT NULL REFERENCES organizations(id),
			feature_name TEXT NOT NULL,
			event_count_24h INTEGER NOT NULL,
			updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
			PRIMARY KEY (organization_id, feature_name)
		);`,
		`CREATE TABLE IF NOT EXISTS collection_runs (
			id BIGSERIAL PRIMARY KEY,
			collected_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
			organizations_count INTEGER NOT NULL,
			total_slo_units INTEGER NOT NULL,
			note TEXT NOT NULL
		);`,
	}

	for _, statement := range statements {
		if _, err := pool.Exec(ctx, statement); err != nil {
			return err
		}
	}
	return nil
}

func seedOrganizations(ctx context.Context, pool *pgxpool.Pool) error {
	for _, org := range demoOrganizations {
		_, err := pool.Exec(ctx, `
			INSERT INTO organizations (id, name, tier, region, customer_success_owner)
			VALUES ($1, $2, $3, $4, $5)
			ON CONFLICT (id) DO UPDATE SET
				name = EXCLUDED.name,
				tier = EXCLUDED.tier,
				region = EXCLUDED.region,
				customer_success_owner = EXCLUDED.customer_success_owner;
		`, org.ID, org.Name, org.Tier, org.Region, org.Owner)
		if err != nil {
			return err
		}
	}
	return nil
}

func seedUsageIfEmpty(ctx context.Context, pool *pgxpool.Pool) error {
	var count int
	if err := pool.QueryRow(ctx, `SELECT COUNT(*) FROM resource_usage_current;`).Scan(&count); err != nil {
		return err
	}
	if count > 0 {
		return nil
	}

	rng := rand.New(rand.NewSource(42))
	for i, org := range demoOrganizations {
		base := 70 + i*35 + rng.Intn(20)
		usage := Usage{
			OrgID:                org.ID,
			SLOs:                 base + rng.Intn(40),
			SLOUnits:             base*4 + rng.Intn(200),
			Services:             15 + i*7 + rng.Intn(15),
			Sources:              4 + rng.Intn(10),
			Projects:             3 + rng.Intn(18),
			Users:                15 + i*12 + rng.Intn(40),
			Labels:               120 + i*70 + rng.Intn(200),
			Annotations:          1200 + i*400 + rng.Intn(2500),
			ServiceAccounts:      2 + rng.Intn(10),
			APITokens:            5 + rng.Intn(18),
			ContractSLOUnitLimit: base*7 + 750 + rng.Intn(800),
		}
		if err := upsertCurrentUsage(ctx, pool, usage); err != nil {
			return err
		}
	}
	return nil
}

func runCollection(ctx context.Context, pool *pgxpool.Pool, status *Status) error {
	rng := rand.New(rand.NewSource(time.Now().UnixNano()))
	rows, err := pool.Query(ctx, `
		SELECT organization_id, slos, slo_units, services, sources, projects, users_count,
			labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit
		FROM resource_usage_current
		ORDER BY organization_id;
	`)
	if err != nil {
		return err
	}
	defer rows.Close()

	var current []Usage
	for rows.Next() {
		var usage Usage
		if err := rows.Scan(
			&usage.OrgID,
			&usage.SLOs,
			&usage.SLOUnits,
			&usage.Services,
			&usage.Sources,
			&usage.Projects,
			&usage.Users,
			&usage.Labels,
			&usage.Annotations,
			&usage.ServiceAccounts,
			&usage.APITokens,
			&usage.ContractSLOUnitLimit,
		); err != nil {
			return err
		}
		current = append(current, usage)
	}
	if err := rows.Err(); err != nil {
		return err
	}

	batch := &pgx.Batch{}
	now := time.Now().UTC()
	totalSLOUnits := 0

	for _, usage := range current {
		usage = evolveUsage(usage, rng)
		totalSLOUnits += usage.SLOUnits

		batch.Queue(`
			UPDATE resource_usage_current
			SET slos = $2, slo_units = $3, services = $4, sources = $5, projects = $6,
				users_count = $7, labels = $8, annotations = $9, service_accounts = $10,
				api_tokens = $11, contract_slo_unit_limit = $12, updated_at = NOW()
			WHERE organization_id = $1;
		`, usage.OrgID, usage.SLOs, usage.SLOUnits, usage.Services, usage.Sources, usage.Projects,
			usage.Users, usage.Labels, usage.Annotations, usage.ServiceAccounts, usage.APITokens, usage.ContractSLOUnitLimit)

		batch.Queue(`
			INSERT INTO customer_resource_usage_snapshots (
				snapshot_time, organization_id, slos, slo_units, services, sources, projects,
				users_count, labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit
			) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13);
		`, now, usage.OrgID, usage.SLOs, usage.SLOUnits, usage.Services, usage.Sources, usage.Projects,
			usage.Users, usage.Labels, usage.Annotations, usage.ServiceAccounts, usage.APITokens, usage.ContractSLOUnitLimit)

		queueIntegrationUpdates(batch, usage, rng)
		queueFeatureUpdates(batch, usage, rng)
	}

	batch.Queue(`
		INSERT INTO collection_runs (organizations_count, total_slo_units, note)
		VALUES ($1, $2, $3);
	`, len(current), totalSLOUnits, "local POC simulated snapshot")

	results := pool.SendBatch(ctx, batch)
	defer results.Close()
	for i := 0; i < batch.Len(); i++ {
		if _, err := results.Exec(); err != nil {
			return err
		}
	}

	status.MarkSuccess(now, len(current), totalSLOUnits)
	log.Printf("snapshot written: organizations=%d total_slo_units=%d", len(current), totalSLOUnits)
	return nil
}

func evolveUsage(u Usage, rng *rand.Rand) Usage {
	// Mostly growth, sometimes flat. This makes Grafana time series visibly move.
	u.SLOs += rng.Intn(3)
	u.SLOUnits += rng.Intn(13)
	u.Services += rng.Intn(2)
	if rng.Intn(4) == 0 {
		u.Sources++
	}
	if rng.Intn(5) == 0 {
		u.Projects++
	}
	if rng.Intn(3) == 0 {
		u.Users += rng.Intn(3)
	}
	u.Labels += rng.Intn(20)
	u.Annotations += rng.Intn(250)
	if rng.Intn(6) == 0 {
		u.ServiceAccounts++
	}
	if rng.Intn(5) == 0 {
		u.APITokens++
	}
	return u
}

func queueIntegrationUpdates(batch *pgx.Batch, usage Usage, rng *rand.Rand) {
	for i, name := range integrationNames {
		base := usage.Sources / 3
		active := base + rng.Intn(4)
		if i%3 == 0 {
			active += 2
		}
		if active < 0 {
			active = 0
		}
		batch.Queue(`
			INSERT INTO integration_usage (organization_id, integration_name, active_count, updated_at)
			VALUES ($1, $2, $3, NOW())
			ON CONFLICT (organization_id, integration_name)
			DO UPDATE SET active_count = EXCLUDED.active_count, updated_at = NOW();
		`, usage.OrgID, name, active)
	}
}

func queueFeatureUpdates(batch *pgx.Batch, usage Usage, rng *rand.Rand) {
	for i, name := range featureNames {
		base := usage.Users + usage.Projects + usage.SLOs/4
		events := base + rng.Intn(100)
		if i == 0 {
			events += usage.SLOs
		}
		if strings.Contains(name, "Annotations") {
			events += usage.Annotations / 100
		}
		batch.Queue(`
			INSERT INTO feature_usage (organization_id, feature_name, event_count_24h, updated_at)
			VALUES ($1, $2, $3, NOW())
			ON CONFLICT (organization_id, feature_name)
			DO UPDATE SET event_count_24h = EXCLUDED.event_count_24h, updated_at = NOW();
		`, usage.OrgID, name, events)
	}
}

func upsertCurrentUsage(ctx context.Context, pool *pgxpool.Pool, u Usage) error {
	_, err := pool.Exec(ctx, `
		INSERT INTO resource_usage_current (
			organization_id, slos, slo_units, services, sources, projects, users_count,
			labels, annotations, service_accounts, api_tokens, contract_slo_unit_limit, updated_at
		) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, NOW())
		ON CONFLICT (organization_id) DO UPDATE SET
			slos = EXCLUDED.slos,
			slo_units = EXCLUDED.slo_units,
			services = EXCLUDED.services,
			sources = EXCLUDED.sources,
			projects = EXCLUDED.projects,
			users_count = EXCLUDED.users_count,
			labels = EXCLUDED.labels,
			annotations = EXCLUDED.annotations,
			service_accounts = EXCLUDED.service_accounts,
			api_tokens = EXCLUDED.api_tokens,
			contract_slo_unit_limit = EXCLUDED.contract_slo_unit_limit,
			updated_at = NOW();
	`, u.OrgID, u.SLOs, u.SLOUnits, u.Services, u.Sources, u.Projects, u.Users,
		u.Labels, u.Annotations, u.ServiceAccounts, u.APITokens, u.ContractSLOUnitLimit)
	return err
}

type Status struct {
	StartedAt     time.Time `json:"started_at"`
	LastSuccessAt time.Time `json:"last_success_at,omitempty"`
	RefreshEvery  string    `json:"refresh_every"`
	Organizations int       `json:"organizations"`
	TotalSLOUnits int       `json:"total_slo_units"`
}

func (s *Status) MarkSuccess(ts time.Time, organizations int, totalSLOUnits int) {
	s.LastSuccessAt = ts
	s.Organizations = organizations
	s.TotalSLOUnits = totalSLOUnits
}

func serveHTTP(port string, status *Status) {
	http.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(map[string]string{"status": "ok"})
	})
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(status)
	})

	addr := fmt.Sprintf(":%s", port)
	log.Printf("collector status server listening on %s", addr)
	if err := http.ListenAndServe(addr, nil); err != nil {
		log.Printf("status server stopped: %v", err)
	}
}

func env(key, fallback string) string {
	value := strings.TrimSpace(os.Getenv(key))
	if value == "" {
		return fallback
	}
	return value
}

func envInt(key string, fallback int) int {
	value := strings.TrimSpace(os.Getenv(key))
	if value == "" {
		return fallback
	}
	parsed, err := strconv.Atoi(value)
	if err != nil {
		return fallback
	}
	return parsed
}
