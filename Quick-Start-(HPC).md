# How to use the images on the HPC bubble

The HPC bubble does not have podman or docker, but it uses apptainer, which is slightly different.

You first have to pull the image, which will automatically convert it to apptainer format (this can take a while, even an hour).

The HPC bubble has NVIDIA GPUs, so you will want either `prod-nv` or `prod-test-nv`

```bash
apptainer pull baltig.infn.it:4567/dune/sand-ci/sand-prod-nv
```

## Example job launch

Folder structure

	  ```

	  prod-folder

	  	|___ [input]	  # contains edepsim file, may be stored somewhere else

	  	|___ [weights]    # volumereco weights if weights are not precomputed and stored somewhere else

	  	|___ configs      # contains .json config files and bash scripts if needed

	  	|___ logs

	  	|___ prods

	  ```
Job submission script (runs a job with latest tagged version of sandreco):
	  

	  ```bash

	  #!/bin/bash

	  #

	  #SBATCH --job-name=<job name>

	  #SBATCH --output=<path/to/logs.log>

	  #SBATCH --partition=bare-metal-nodes

	  #SBATCH --mem=128G

	  #SBATCH --ntasks=4 

	  #SBATCH --gres=gpu:1

	  

	  DUNE_PATH=/storage-hpc/dune/

	  PROD_DIR=$DUNE_PATH/<path/to/prodddir>/

	  

	  apptainer run --nv --no-home \

	                --bind $PROD_DIR/weights:/home/sand/weights \

	  	          --bind $PROD_DIR/prods:/home/sand/prods \

	                --bind $PROD_DIR/scripts:/home/sand/scripts \

	                --bind </path/to/edepsim/input/directory>:/home/sand/input \

	                $DUNE_PATH/sandreco-images/sand-prod-nv_latest.sif \

	                ufwrun /home/sand/configs/<configfile.json

	  ```
