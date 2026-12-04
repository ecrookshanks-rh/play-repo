# Steps for updating base images and/or deploying a new app image

### Step 1 - Get the latest image tag value

locate the base image in GCP.  It is in the projet `prj-fe-secure-images`, located in
 the `Artifact Registry` in the in the folder `scanned-base-images`.  Search for the image and 
 note the latest tag value.  It is probably in a env-year-monthday format, such as `QA-20260902-085828`

**NOTE:** This project/repository has folders that are relevant to different stages of this process.

**FOR APPS**

Each applicaiton has a folder under `FordEnergy-DMZ` where the newly create application images are placed once
they are copied over from the BOBM project. Each as a number of packages in the `Packages` section, one for each
of the individual applications.  Once copied, each application will have a new tag.  The new image tag will be found
in the example docker pull statement, which will be similar to 
`docker pull ghcr.io/fordenergy-dmz/spc/spc-system:v2.1.4_2026-11-12`
of which the `v2.1.4_2026-11-12` is the new tag.


### Step 2 - Update the tag in each of the Dockerfiles 
For whichever application (examples will be MWR), go to the application repository (`FordEnergy-Cell/MWR`)
and locate the `Dockerfile` folder.  In that folder are one or more Dockerfiles that will have to be updated 
with the latest tag.
For a base image, this could be something similar to: 

`FROM us-central1-docker.pkg.dev/prj-fe-secure-images/scanned-base-images/cgr-openjdk-17-dev:20260826`

**FOR APPS** 

The docker file must be modified for each app, so in the `Dockerfile` folder, in each file 
(`Dockerfile-mrw-app`, `Dockerfile-mwr-front`, `Dockerfile-mwr-job`, etc.) the tags must be updated.  For an application this
will be statement such as:
`COPY --from=ghcr.io/fordenergy-dmz/mwr/mwr-app:v2.1.6_2026-10-29 /data/server/ /data/server/ `

**NOTE** that for 'front' applcations, the tag may have to be changed in TWO places becuase there is a separate step
which copies the nginx/conf.d file.

Do this update in a branch, and then create PR to merge to main with the new tags. This triggers 
"Build images in QA quarantine and promote to qa-secure" workflow in `FordEnergy-Cell/Orchestration` repository.
After this action runs, the image should appear in the project `prj-fe-container-images` project, in the `Artifact Registry/unscanned-app-images` folder.


### Step 3 - Promote from the app repository
Go to the application repository, in this case `FordEnergy-Cell/MWR`, and run the "Promote QA" action.  This will run 
a workflow that scans the image and creates a PR in the Orchestration project.

**NOTE:** This step involves the use of a file, `base_image_allowed_cves.json` which is in `prj-fe-automation` project, 
in a bucket called `fe-cvs-store`.  This file may need to be updated if the scanning fails due to non-allowed CVEs.

### Step 4 - Approve the PR 

Approve the PR in the Orchestration project, which moves the image to the `prj-fe-secure-images` project, 
into the `Artifact Registry/qa-scanned-app-images` folder.  Note that this will generate a new tag, and this
new tag will be updated in the next step.

**NOTE** Lately, this PR in the `Orchestration` project requires an approval from someone in FE. Once this is completed the code 
can be merged and the image will **then** the process will continue.

### Step 5 - Deploy the Application
Before deployment, the new tag must be updated in the helm file.  In the current environment, this is `values-qa.yaml`.  
This might be found in different locations in different projects.  For example, in the MWR project, this is 
in `/helm-values`, while in the iPaas project this is in `iPaas/openshift/helm-values`.  Notice that the filename is the
 same in both cases and is environment specific.

Once the tag has been updated, the application can be deployed using the `FordEnergy-Cell/openshift-app-deploy` action of `Deploy Application` and choosing the appropriate application and parameter values. 

### Promote to UAT
Back to the Github project, and run the `Promotion` action again, but this time, choose `UAT` as the target.  This will 
generate a new PR in the Orchestration project.  This will have to be approved by both someone on the RH team and a
member of FE.  Once this is merged, this will create a new image/tag in the `uat-scanned-app-images`.  Once this is 
generated, update the appropriate `values-uat.yaml` file, and then deploy the app into UAT by running the standard 
application deploy script, using the appropriate values.
