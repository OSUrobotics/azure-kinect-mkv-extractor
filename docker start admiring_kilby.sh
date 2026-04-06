cd ~/data
docker start admiring_kilby
docker run  -v ./output.mkv:/home/vscode/azure-kinect-mkv-extractor/input_data/input_data.mkv:ro -v ./:/home/vscode/azure-kinect-mkv-extractor/extraction_folder:rw -v ./extract.py:/home/vscode/extract.py:ro -u vscode --network=host -it jostan86/azure-kinect-mkv-extractor:latest
cd /home/vscode/azure-kinect-mkv-extractor/

python3 extract.py --start=3.0 --stop=15.0 --depth --color --imu --camera_calibration input_data/input_data.mkv extraction_folder/

