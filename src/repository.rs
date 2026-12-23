use battery_model::BatteryHealth;
use clickhouse::Client;

/// What the routes need from storage, so they can be tested against a fake.
pub trait Store: Send + Sync + 'static {
    fn ping(&self) -> impl Future<Output = Result<(), String>> + Send;
    /// Saves all the samples in one insert.
    fn save(&self, samples: Vec<BatteryHealth>) -> impl Future<Output = Result<(), String>> + Send;
}

impl Store for BatteryRepository {
    async fn ping(&self) -> Result<(), String> {
        BatteryRepository::ping(self).await.map_err(|e| e.to_string())
    }

    async fn save(&self, samples: Vec<BatteryHealth>) -> Result<(), String> {
        BatteryRepository::save(self, samples).await.map_err(|e| e.to_string())
    }
}

pub struct BatteryRepository {
    client: Client,
}

impl BatteryRepository {
    pub fn new(url: &str, database: &str, user: &str, password: &str) -> Self {
        let client = Client::default()
            .with_url(url)
            .with_database(database)
            .with_user(user)
            .with_password(password);
        Self { client }
    }

    /// Round trip to ClickHouse: the server is useless without it, so this is
    /// what the /ping health check answers on.
    pub async fn ping(&self) -> Result<(), clickhouse::error::Error> {
        self.client.query("SELECT 1").execute().await
    }

    pub async fn save(&self, mut samples: Vec<BatteryHealth>) -> Result<(), clickhouse::error::Error> {
        for health in samples.iter_mut().filter(|h| h.date_time == 0) {
            health.date_time = std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .map_or(0, |d| d.as_secs() as u32);
        }
        let Some(health) = samples.last() else { return Ok(()) };
        let mut insert = self.client.insert::<BatteryHealth>("battery_health_buffer").await?;
        for sample in &samples {
            insert.write(sample).await?;
        }
        insert.end().await?;

        tracing::info!(
            "Battery health saved: samples={}, last: device={}, cycles={}, health={}%, charge={}%, temp={:?}°C, charging={}",
            samples.len(),
            health.device_id,
            health.cycle_count,
            health.health_percent,
            health.current_charge,
            health.temperature,
            health.is_charging,
        );

        Ok(())
    }
}
