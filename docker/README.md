# Containerised Coriolis Argo decoder

This folder builds and validates a Docker image of the Coriolis real-time Argo decoder (`decode_argo_2_nc_rt`), compiled with MATLAB Compiler. Running the image requires neither MATLAB nor a MATLAB licence: it ships the MATLAB Runtime, limited to the components the decoder needs.

| Item | Value |
| --- | --- |
| Published image | `ghcr.io/euroargodev/decargo:088a` |
| Decoder version | `CODA_088a` |
| MATLAB / MATLAB Runtime | R2026a Update 4 |
| Base system | Ubuntu 24.04 |
| Image size | 1.2 GB download, 3.2 GB on disk |
| Test dataset | `test_decargo.tar.gz`, attached to the `decargo-088a` release |

## Quick start

Requirements:

- Linux x86_64 with Docker, and an account allowed to use it: `docker run --rm hello-world` must work. Otherwise, an administrator adds the account to the `docker` group (`sudo gpasswd -a <account> docker`), then the account logs in again. Membership of this group is equivalent to root access on the machine.
- `ncdump` (package `netcdf-bin` on Debian and Ubuntu, `netcdf` on RHEL and Rocky) for the validation script.
- A `bash` shell: the commands below do not work in `csh` or `tcsh`. If needed, start `bash` first.
- About 4 GB free for Docker and 100 MB for the test dataset.

```bash
docker pull ghcr.io/euroargodev/decargo:088a
```

Download `test_decargo.tar.gz` and `run_test.sh` from the [`decargo-088a` release](https://github.com/euroargodev/Coriolis-data-processing-chain-for-Argo-floats/releases/tag/decargo-088a), then check the installation:

```bash
sha256sum test_decargo.tar.gz   # cf32005ef0af119a1a40860bc2d1d59c8612be93ef45519ade9ad989e93d0f13
tar xzf test_decargo.tar.gz
chmod +x run_test.sh
./run_test.sh -d test_decargo
```

The test decodes float 5907190 (ARVOR PFV2 Iridium SBD, 166 cycles) and compares the result with the reference outputs. It takes 3 to 7 minutes, less on a local disk than on a network file system. A correct installation ends with:

```
[0] Prérequis
  prérequis présents (jeu monté sous /data/test_decargo)
...
  [OK]    pas de plantage du décodeur
  [OK]    flotteur 5907190 traité
  [OK]    messages ERROR/WARNING identiques à la référence (17 messages)
  [OK]    liste des fichiers NetCDF identique (352 fichiers)
  [OK]    contenu NetCDF identique pour 352 fichiers (hors dates)
  [OK]    rapport XML produit
 RÉSULTAT : SUCCÈS - sorties conformes à la référence
```

## Validating an image with `run_test.sh`

```bash
./run_test.sh -d <test dataset> [-i <image>] [-w <WMO>]
```

| Option | Meaning | Default |
| --- | --- | --- |
| `-d` | test dataset folder (required) | none |
| `-i` | image to test | `ghcr.io/euroargodev/decargo:088a` |
| `-w` | float WMO number | `5907190` |

The script never modifies the dataset. It copies `INPUT/` into `<dataset>/CHECK_RESULTS/run/` (the decoder moves the Iridium files it processes), writes the decoder configuration there with `<local_path>` replaced by `/data`, runs the container and checks:

1. no decoder or MATLAB Runtime crash;
2. the float was actually processed;
3. ERROR/WARNING messages identical to the reference log (environment-specific paths are normalised);
4. same list of NetCDF files as `REF_OUTPUT_TO_CHECK/NETCDF`;
5. same NetCDF content, ignoring `DATE_CREATION`, `DATE_UPDATE` and `HISTORY_DATE`;
6. an XML report was produced.

Exit code: `0` on success, `1` if a check fails (details in `<dataset>/CHECK_RESULTS/`), `2` on a usage or prerequisite error. The dataset folder may be renamed freely: the name expected inside the container is read from the configuration.

> The decoder exits with code `0` even when it fails internally. Rely on `run_test.sh`, or on the `ERROR:` lines of the decoder log, rather than on the container exit code.

## Running the decoder

The image entry point is the decoder launcher: pass the decoder parameters after the image name, **one shell argument per parameter**, without quotes or commas.

```bash
docker run --rm \
    --user $(id -u):$(id -g) \
    -v /path/to/my_dataset:/data/my_dataset \
    ghcr.io/euroargodev/decargo:088a \
        rsynclog all \
        configfile /data/my_dataset/INPUT/CONFIGURATION_DECODER/_argo_decoder_conf.json \
        floatwmo 5907190
```

- Paths inside the JSON configuration must point to the volumes **as mounted in the container** (here `/data/my_dataset/...`).
- `--user` makes the produced files belong to the calling user; the mounted folders must be writable by that user.
- Outputs go to the folders named in the configuration: NetCDF files under `DIR_OUTPUT_NETCDF_FILE/<WMO>/`, log under `DIR_OUTPUT_LOG_FILE`, report under `DIR_OUTPUT_XML_FILE`.
- The decoder updates the Iridium data folder (`IRIDIUM_DATA_DIRECTORY`) as it processes files: running it twice on the same input processes nothing the second time.

## Folder contents

| File | Role |
| --- | --- |
| `compile_decargo.sh` | compiles the decoder (`../decArgo_soft`) with `mcc` into `build/` |
| `runtime_docker/Dockerfile.deps` | Ubuntu 24.04 base image with the MATLAB Runtime system dependencies |
| `runtime_docker/Dockerfile.runtime-min` | installs the minimal MATLAB Runtime on top of that base |
| `Dockerfile` | adds the compiled decoder to the Runtime image |
| `run_test.sh` | acceptance test against a reference dataset |

## Building the image

Steps 1 and 2 require MATLAB R2026a with MATLAB Compiler; step 3 only needs Docker. All commands are run from this `docker/` folder of a repository checkout; the decoder sources are read from `../decArgo_soft`, and all generated files stay in `docker/` (`build/` and the Runtime installer are ignored by Git).

**1. Compile the decoder**

```bash
chmod +x compile_decargo.sh run_test.sh
./compile_decargo.sh -m /path/to/matlab/R2026a/bin
```

This writes `build/decode_argo_2_nc_rt` and its launcher. The `mcc` options are documented in the script; three of them are easy to forget and break the decoder at run time:

| Option | Why |
| --- | --- |
| `-a ../config/_techParamNames -a ../config/_configParamNames` | the `_tech_param_name_<id>.json` and `_config_param_name_<id>.json` tables are looked up by name |
| `-a ./sub_foreign/gsw_data_v3_0.mat` | TEOS-10 data loaded by `gsw_SAAR` through `which()`, not detected by dependency analysis |
| `-a ./sub_foreign/gsw_gibbs.p` | P-code function called by the TEOS-10 routines |

`sub_foreign` is added with `-I` (only the called code is included), because the folder contains files that do not parse.

**2. Build the minimal MATLAB Runtime installer**

The full MATLAB Runtime installer of the **same** release and update as MATLAB must be in `<matlabroot>/toolbox/compiler/deploy/glnxa64/MCRInstaller.zip` (get it with `compiler.runtime.download`). Then:

```bash
matlab -batch "compiler.runtime.customInstaller('decArgoRuntime', 'build/buildresult.json', \
  'OutputDir', 'runtime_docker', 'RuntimeDelivery', 'installer')"
```

This produces `runtime_docker/decArgoRuntime.install` (about 1.3 GB, not versioned), which installs only the components listed in `build/requiredMCRProducts.txt`.

**3. Build the images**

```bash
cd runtime_docker
docker build -f Dockerfile.deps -t matlabruntimebase/r2026a/release/update4 .
docker build -f Dockerfile.runtime-min -t decargo-runtime:r2026a .
cd ..
docker build -t ghcr.io/euroargodev/decargo:088a .
```

**4. Validate, then publish**

```bash
./run_test.sh -d /path/to/test_decargo -i ghcr.io/euroargodev/decargo:088a
docker push ghcr.io/euroargodev/decargo:088a
```

Publishing requires a GitHub personal access token (classic) with `write:packages`, authorised for the `euroargodev` organisation if SSO is enforced.

## Updating

| Change | Action |
| --- | --- |
| New decoder version | steps 1, 3 and 4 with a reference dataset produced by the **same** decoder version; new image tag |
| `requiredMCRProducts.txt` changed after compilation | also step 2 |
| `config/_techParamNames` or `_configParamNames` changed | steps 1, 3 and 4 (the tables are embedded in the executable) |
| Decoder JSON configuration changed | nothing: it is read at run time |
| New MATLAB release or update | replace `MCRInstaller.zip`, update the image names in the Dockerfiles, then all steps |

## Licence

The decoder is distributed under the repository licence. The image contains the MATLAB Runtime, which is subject to the [MATLAB Runtime licence](https://www.mathworks.com/products/compiler/matlab-runtime.html) by MathWorks; using the image implies accepting its terms.
