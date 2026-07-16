## Option 1: Run Locally
### Azure-kinect-mkv-extractor
Used to extract pointclouds, depth, ir, camera information, color, imu and transformations from a recorded azure connect mkv file. Built off of the python wrapper for the azure sdk Pyk4a: https://github.com/etiennedub/pyk4a. Requires you to have the Azure SDK already installed.

### Install Prerequisites
##### Azure Specific - these are the (someone clunky) original instructions
# Actual ubuntu 22.4 commands below
Azure SDK: https://github.com/microsoft/Azure-Kinect-Sensor-SDK

Pyk4a: https://github.com/etiennedub/pyk4a

Ubuntu:
## First, install the libsound library
# Add the Ubuntu 20.04 repository paths
sudo apt-add-repository -y "deb http://archive.ubuntu.com/ubuntu focal main"
sudo apt-add-repository -y "deb http://archive.ubuntu.com/ubuntu focal universe"
sudo apt update

# Install the sound libraries natively
sudo apt install -y libsoundio1 libsoundio-dev

# Remove the 20.04 repository to keep your system clean
sudo apt-add-repository -r -y "deb http://archive.ubuntu.com/ubuntu focal main"
sudo apt-add-repository -r -y "deb http://archive.ubuntu.com/ubuntu focal universe"
sudo apt update

## Next install the k4a libraries (all but tools)
mkdir -p ~/k4a_fix && cd ~/k4a_fix

# Download the three core deb files using a curl data pipeline
curl -sSL -o libk4a.deb https://packages.microsoft.com/ubuntu/18.04/prod/pool/main/libk/libk4a1.4/libk4a1.4_1.4.1_amd64.deb
curl -sSL -o libk4a-dev.deb https://packages.microsoft.com/ubuntu/18.04/prod/pool/main/libk/libk4a1.4-dev/libk4a1.4-dev_1.4.1_amd64.deb
curl -sSL -o k4a-tools.deb https://microsoft.com

curl -sSL -O https://packages.microsoft.com/config/ubuntu/18.04/packages-microsoft-prod.deb
sudo dpkg -i packages-microsoft-prod.deb

# install the libraries
# Register EULA acceptance key
echo 'libk4a1.4 libk4a1.4/accepted-eula-hash string 0f5d5c5de396e4fee4c0753a21fee0c1ed726cf0316204edda484f08cb266d76' | sudo debconf-set-selections

# Unpack and verify dependencies locally
sudo apt install -y ./libk4a.deb ./libk4a-dev.deb 

sudo apt update
sudo apt install k4a-tools

# Finally, the easy one 
pip install pyk4a

# Check k4a install
At this point, you can run k4aviewer and it should pop up the mkv viewer


##### Python
Open3d, Opencv, Numpy. Note: k4a needs an older version of numpy. This is saved in requirements.txt

```pip3 install open3d numpy==1.26.4 opencv-python pyk4a```

You may also need to add this line to your .bashrc to have the default library location. Don't forget to source the .bashrc file after adding this line.

```export LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH```


### Example Usage
1. Simplest way to get all the data from every frame of a mkv:
``` python3 extract.py -a vid_dir/test_vid.mkv extraction_folder ```

2. Extracts the pointcloud, color frames and camera calibration from test_vid.mkv and saves it to the extraction folder:
``` python3 extract.py -p -c -cc vid_dir/test_vid.mkv extraction_folder ```

3. Same as above but starts at 3.5s mark and ends at the 5.5s mark:
``` python3 extract.py -p -c -cc --start 3.5 --stop 5.5 vid_dir/test_vid.mkv extraction_folder ```

4. Extracts the colorized depth images with a clipping range of 0 to 1500 from test_vid.mkv and saves it to the extraction folder:
``` python3 extract.py -dcol -cr 0 1500 vid_dir/test_vid.mkv extraction_folder ```


For a full list of optional arguments use the help flag: ```python3 extract.py -h```

### All optional arguments / Extractable Data
- ```"-s", "--start"```: Sets starting position in seconds. Default=0.0

- ```"-e", "--stop"```: Sets ending position in seconds. Default=EOF

- ```"-d", "--depth"```: Optional flag to save depth mask data.

- ```"-p", "--pointcloud"```: Optional flag to save pointcloud data from depth image transformed to color image space.

- ```"-c", "--color"```: Optional flag to save color image data.

- ```"-imu", "--imu"```: Optional flag to save imu data.

- ```"-ir", "--ir"```: Optional flag to save ir data.

- ```"-ctd", "--color_to_depth"```: Optional flag to save color image transformed to depth image space

- ```"-dtc", "--depth_to_color"```: Optional flag to save depth image transformed to color image space

- ```"-dtp", "--depth_to_point"```: Optional flag to save depth image transformed to a pointcloud without transforming it to color image space first.

- ```"-itc", "--ir_to_color"```: Optional flag to save ir image transformed to color image space.

- ```"-dcol", "--depth_colorized"```: Optional flag to save colorized depth image (visualization purposes).

- ```"-cr", "--clipping_range"```: Optional values to set the clipping range for the colorized depth image. Default=0, 5000

- ```"-cc", "--camera_calibration"```: Optional flag to save all camera calibration parameters.

- ```"-a", "--all"```: Optional flag to save all possible data.

  ###### Required Arguments
- ```"MKV_PATH"```: Path to Azure MKV file.
- ```"OUTPUT_PATH"```: Path to output directory (ie: path/to/dir/extraction_folder )

## Option 2: Run with Docker

A docker image has been created with all the needed dependencies so that the extract.py script can be run with very little setup. 

### Setup

Pull the docker image: ```docker pull jostan86/azure-kinect-mkv-extractor:latest```

Clone this repository and add executable permissions to needed helper scripts.
```/bin/bash
cd /where/you/want/to/put/package
git clone https://github.com/Keeganfn/azure-kinect-mkv-extractor.git
cd azure-kinect-mkv-extractor/docker
sudo chmod +x run_in_docker.sh
sudo chmod +x run_in_docker_wrapper.sh
```
### Usage 

The two helper scripts available in the ```docker/``` directory are provided to simplify usage. ```run_in_docker.sh``` sets up the docker run command for using the docker image. ```run_in_docker_wrapper.sh``` is a wrapper for ```run_in_docker.sh``` which allows you to set the input arguments more easily.

```run_in_docker.sh``` expects arguments as: ```./run_in_docker.sh <input_file_path> <extraction_folder_path> [run_options]```

The run options are equivalent to those discussed in the [Optional Arguments section](#all-optional-arguments--extractable-data) above. Therefore the run commands look very similar to those given in the [Example Usage section](#example-usage), except the run options are moved to the end and it's advisable to use absolute paths.

#### Example Usage Docker
1. Simplest way to get all the data from every frame of a mkv:
```./run_in_docker.sh /path/to/test_vid.mkv /path/to/extraction_folder -a```

2. Extracts the pointcloud, color frames and camera calibration from test_vid.mkv and saves it to the extraction folder:
```./run_in_docker.sh /path/to/test_vid.mkv /path/to/extraction_folder -p -c -cc```

3. Same as above but starts at 3.5s mark and ends at the 5.5s mark:
```./run_in_docker.sh /path/to/test_vid.mkv /path/to/extraction_folder -p -c -cc --start 3.5 --stop 5.5 ```

4. Extracts the colorized depth images with a clipping range of 0 to 1500 from test_vid.mkv and saves it to the extraction folder:
``` ./run_in_docker.sh /path/to/test_vid.mkv /path/to/extraction_folder -dcol -cr 0 1500```

### Building the Image
The Dockerfile and ```build_docker_image.sh``` script are available for reference or to build the image locally if you want. However it may no longer work given dependency changes.
