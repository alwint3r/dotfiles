This works for me.

## Install

- Existing shell installer: `./install.sh`
- Python installer: `python3 install.py`

Both installers also link Pi's `AGENTS.md` into `~/.pi/agent/AGENTS.md` and Pi extensions into `~/.pi/agent/extensions/`.

### Sync Azure Foundry models for Pi

Edit [pi/agent/azure-foundry.json](pi/agent/azure-foundry.json) to add, update, or remove deployments. Use the Azure deployment name as each model's `id`. The Python installer replaces the entire `providers.azure-foundry` entry in `~/.pi/agent/models.json`. It preserves other providers and top-level settings.

1. On a new machine, set `AZURE_FOUNDRY_ENDPOINT` to your resource URL, for example `https://my-resource.services.ai.azure.com/openai/v1`. The installer adds `/openai/v1` if needed. If the variable is unset, it reuses the existing Foundry `baseUrl`.
2. Set `AZURE_FOUNDRY_API_KEY` in the environment where you run Pi. The installer writes the literal reference `$AZURE_FOUNDRY_API_KEY`. Keep the key itself out of Git.
3. From the repository root, run `python3 install.py --foundry` (`python install.py --foundry` on Windows) to sync only the models.
4. Open `/model` in Pi to reload the file and select a deployment.

The full `python3 install.py` command also syncs Foundry when an endpoint is available. With no endpoint, the full install skips Foundry and `--foundry` reports an error. The shell installer leaves Pi models unchanged.
