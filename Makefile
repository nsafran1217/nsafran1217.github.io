TEMPLATES = src/templates/header.x src/templates/footer.x src/templates/article.xslt src/templates/blog_index_head.x src/templates/nav.xml src/templates/category_head.x src/lib-categories.sh

# Get all md and xml files, with some exclusions
src_md = $(shell find . -mindepth 2 -name '*.md' -not -path './src/*' -not -path './img/*')
src_xml = $(shell find . -name '*.xml' -not -path './src/*' -not -path './img/*' -not -path './sitemap.xml' -not -path './blog/index.xml')

posts   = index.html blog/index.html $(src_md:.md=.html) $(src_xml:.xml=.html)

all: strip-metadata $(posts) sitemap.xml sync-mirror

.PHONY: all strip-metadata sync-mirror mirror-index


# Generate all pages stored as .md
%.html: %.md $(TEMPLATES)
	./src/gen-page.sh $<

# Generate all pages stored as .xml
%.html: %.xml $(TEMPLATES)
	xsltproc -o $@ src/templates/article.xslt $<

# Generate blog index page
blog/index.html: $(src_md) $(TEMPLATES) src/gen-categories.sh
	./src/gen-blog-index.sh

# Generate home page
index.html: index.md $(wildcard blog/*.md) $(TEMPLATES)
	./src/gen-home-page.sh


# make sitemap
sitemap.xml: $(posts)
	./src/gen-sitemap.sh

# Strip EXIF/GPS metadata from images
strip-metadata:
	./src/strip-metadata.sh

# Generate Apache-style directory listings for the file mirror
mirror-index:
	./src/gen-mirror-index.sh files.nsafran.com

# Sync file mirror. Listings can change without changing size, so they are
# re-copied by checksum after the size-only sync.
sync-mirror: mirror-index
	@echo "Syncing files.nsafran.com/ -> r2:ns-mirror"
	rclone sync files.nsafran.com/ r2:ns-mirror --s3-no-check-bucket --s3-no-head --size-only -v --stats-one-line
	rclone copy files.nsafran.com/ r2:ns-mirror --include "index.html" --s3-no-check-bucket --s3-no-head --checksum -v --stats-one-line
