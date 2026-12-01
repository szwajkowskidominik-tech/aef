#!/bin/sh
set -eu
BASE='https://headless-wugkmxmqtfx-szwajkowskidominik-1412.wix-site-host.com'
mkdir -p public/js/wix
for f in index.html dziekujemy.html robots.txt js/aef-forms.js js/wix/address-templates.generated.js js/wix/client.js js/wix/config.js js/wix/form-store.js js/wix/forms-address-core.js js/wix/forms-core.js js/wix/forms-types.js js/wix/forms.js js/wix/media.js js/wix/rich-content.js js/wix/submissions-core.js js/wix/submissions.js; do
  curl --fail --silent --show-error --location --retry 3 "$BASE/$f" -o "public/$f"
  test -s "public/$f"
done
grep -q 'Akademia Edukacji Farmaceutycznej' public/index.html
echo "AEF: all 16 public files downloaded and verified."
