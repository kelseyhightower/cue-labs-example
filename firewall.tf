resource "google_compute_firewall" "default" {
  name    = "production"
  network = google_compute_network.default.name

  allow {
    protocol = "icmp"
  }

  allow {
    protocol = "tcp"
    ports    = ["443", "30001"]
  }

  source_tags = ["web"]
}

resource "google_compute_network" "default" {
  name = "production"
}
