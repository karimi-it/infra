ui            = true
disable_mlock = true

listener "tcp" {
  address         = "0.0.0.0:8200"
  cluster_address = "0.0.0.0:8201"
  tls_disable     = true   # TLS ends at nginx. See README.
  telemetry {
    unauthenticated_metrics_access = true
  }
}

storage "raft" {
  path = "/vault/file"
  retry_join { leader_api_addr = "http://vault-1:8200" }
  retry_join { leader_api_addr = "http://vault-2:8200" }
  retry_join { leader_api_addr = "http://vault-3:8200" }
}

telemetry {
  prometheus_retention_time = "12h"
  disable_hostname          = true
}
