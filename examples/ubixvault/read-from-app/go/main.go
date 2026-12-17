// Read one secret from uBixVault with HashiCorp's Vault Go client, unchanged:
// uBixVault speaks the Vault HTTP API.
//
// Usage: VAULT_ADDR=http://127.0.0.1:8200 VAULT_TOKEN=<scoped token> go run .
package main

import (
	"context"
	"fmt"
	"log"

	vault "github.com/hashicorp/vault/api"
)

func main() {
	// DefaultConfig reads VAULT_ADDR; NewClient reads VAULT_TOKEN.
	client, err := vault.NewClient(vault.DefaultConfig())
	if err != nil {
		log.Fatal(err)
	}

	// KVv2("secret") adds the /data/ segment, so this reads secret/data/app.
	secret, err := client.KVv2("secret").Get(context.Background(), "app")
	if err != nil {
		log.Fatal(err) // a 403 here means the token's policies do not grant read
	}
	fmt.Printf("api_key from version %d: %v\n", secret.VersionMetadata.Version, secret.Data["api_key"])
}
