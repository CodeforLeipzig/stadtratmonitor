# Stadtratmonitor

**Offical site:** [stadtratmonitor.leipzig.codefor.de](https://stadtratmonitor.leipzig.codefor.de/)

## Usage / Features
The Stadtratmonitor Leipzig is a lightweight user interface for performing full text searches against paper contents issued to the city council of Leipzig. Note, this solution uses the data from [Ratsinformationssystem Leipzig](https://ratsinformation.leipzig.de/allris_leipzig_public/) that also offers [text search capabilities](https://ratsinformation.leipzig.de/allris_leipzig_public/vo040).

### Sorting
 * Sort by date, paper was issued

![Papers sorted by publishing date](https://cloud.githubusercontent.com/assets/994131/14060246/b29c0356-f35e-11e5-837a-2106dd274694.JPG)

 * Sort by relevance, e.g. how often the search keyword appears inside the title resp. the content of the paper

![Papers sorted by relevance](https://cloud.githubusercontent.com/assets/994131/14060257/f7491002-f35e-11e5-9d39-f36b81c35c33.JPG)

### Filtering
 * By paper type

![Filter by paper type](https://cloud.githubusercontent.com/assets/994131/14060263/28c9d800-f35f-11e5-8c56-e8d208d85916.JPG)

 * By originator

![Filter by originator](https://cloud.githubusercontent.com/assets/994131/14060267/4fa539a6-f35f-11e5-981e-2467daf2dee2.JPG)

### Staying up-to-date
#### General
 * Subscribing
  * [Google Chrome RSS extension](https://chrome.google.com/webstore/detail/rss-subscription-extensio/nlbjncdgjeocebhnmkbbbdekmmmcbfjd?hl=de)
  * [Firefox RSS extension](https://addons.mozilla.org/en-US/firefox/addon/rss-feed-icon-in-navbar/)
 * Reading
  * [Google Chrome Extension](https://chrome.google.com/webstore/detail/rss-feed-reader/pnjaodmkngahhkoihejjehlcdlnohgmp)
  * [Firefox Extension](https://addons.mozilla.org/en-US/firefox/addon/simple-rss-reader-srr)
  * [RSSOWL](http://www.rssowl.org/)

#### Example using Firefox and RSSOWL
Click on the newsfeed icon in the address bar
![Abonnieren mit Firefox](https://cloud.githubusercontent.com/assets/994131/14060508/fe7f4514-f366-11e5-85ae-2fa2e50b91ea.JPG)

Copy the URL from the address bar
![URL kopieren](https://cloud.githubusercontent.com/assets/994131/14060515/30140e98-f367-11e5-9c77-86ba626e3c1b.JPG)

Create a new Feed in RSSOWL and paste the just copied URL in the form
![Neuen Feed in RSSOWL erstellen](https://cloud.githubusercontent.com/assets/8532690/14472067/bbc5a64e-00f1-11e6-8e3e-551067b508e3.png)

When updating the feed in RSSOWL (or any other RSS reader of your choice) time after time all new papers matching the search query criteria will appear.

## Setup
There are two ways to run this app: using a local development setup, or using
docker.

### Local machine setup
1. Install Ruby 3.4, Bundler, OpenSearch
2. Start OpenSearch: `opensearch`
3. Setup Rails app: `bundle && bundle exec rake db:setup`
4. Build frontend assets: `yarn && yarn build && yarn build:css`
5. See “[Importing data via Allris Scraper](#importing-data-via-allris-scraper-optional)” below
6. Start Rails server: `bundle exec rails s`
7. Open [localhost:3000](http://localhost:3000)

### Using Container (Docker/Podman/…)

#### Prerequisites
1. [Install Yarn](https://classic.yarnpkg.com/lang/en/docs/install/#debian-stable)
2. [Install Docker and Docker Compose](https://docs.docker.com/compose/install/)
3. Start a local Docker registry on `localhost:5000`:
   ```bash
   docker run -d -p 5000:5000 --name registry registry:2
   ```

#### Building container images
The project uses a local registry at `localhost:5000/stadtratmonitor/` for container images.
There are four images:

| Image | Purpose |
|-------|---------|
| `base` | Ruby 3.4 + bundler + node, no app code |
| `develop` | Base + development gems, hot-reload |
| `deploy` | Base + production gems, runs as `srm` user |
| `test` | Base + test gems |

Build and push all images:
```bash
# Build base image first (others depend on it)
docker build -f container/base/Dockerfile -t localhost:5000/stadtratmonitor/base:latest .
docker push localhost:5000/stadtratmonitor/base:latest

# Then build the others
docker build -f container/develop/Dockerfile -t localhost:5000/stadtratmonitor/develop:latest .
docker push localhost:5000/stadtratmonitor/develop:latest

docker build -f container/deploy/Dockerfile -t localhost:5000/stadtratmonitor/deploy:latest .
docker push localhost:5000/stadtratmonitor/deploy:latest

docker build -f container/test/Dockerfile -t localhost:5000/stadtratmonitor/test:latest .
docker push localhost:5000/stadtratmonitor/test:latest
```

#### Running the application
1. Build frontend assets: `yarn && yarn build && yarn build:css`
2. Start the application: `docker-compose up -d`
3. Initialize the database: `docker exec stadtratmonitor-web sh -c "rake db:setup && rake import_papers && rake index:rebuild"`
4. Open [localhost:3000](http://localhost:3000)

#### Services
| Service | URL | Description |
|---------|-----|-------------|
| Web app | http://localhost:3000 | Rails application |
| OpenSearch | http://localhost:9215 | Search engine |
| OpenSearch Dashboards | http://localhost:5601 | OpenSearch UI |

### Importing data via Allris Scraper (optional)
1. You can use [our Allris Scraper](https://github.com/CodeforLeipzig/allris-scraper) to download the papers (resp. their links) from the [OPARL](https://oparl.org/) API, this will produce an input.json file
2. Put this input.json to a public web server and set the URL to this file then in:
   `app/controllers/import_controller.rb` and `lib/tasks/import_papers.rake`

### Importing old Elasticsearch dumps
If you have old Elasticsearch dump files (NDJSON format), use the provided conversion script:

```bash
# Convert the dump to the app's input.json format
ruby convert_dump.rb dump/srm_development_papers.json > converted_input.json

# Import into the running app
 docker cp converted_input.json stadtratmonitor-web:/app/converted_input.json
docker exec stadtratmonitor-web sh -c "cd /app && bundle exec rails runner 'Paper.import_from_json(File.read(\"converted_input.json\"))'"
docker exec stadtratmonitor-web sh -c "cd /app && bundle exec rake index:rebuild"
```

Or use the all-in-one script:
```bash
./setup_and_import.sh
```

### Running tests
Assuming docker and docker-compose is installed:
1. `docker-compose run web bin/run-tests`
