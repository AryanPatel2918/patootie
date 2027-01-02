// One-time upload of the catalog images into the Supabase paintings bucket.
// Run from the repo root. Do not commit the service role key.
//
// SUPABASE_URL="https://YOUR_PROJECT.supabase.co" \
// SUPABASE_SERVICE_ROLE_KEY="YOUR_SERVICE_ROLE_KEY" \
// node supabase/upload-paintings.mjs

import fs from 'fs';
import path from 'path';

const url = (process.env.SUPABASE_URL || '').replace(/\/$/, '');
const key = process.env.SUPABASE_SERVICE_ROLE_KEY || '';

if (!url || !key) {
  console.error('Set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in the environment.');
  process.exit(1);
}

const catalog = JSON.parse(fs.readFileSync('portfolio-data.json', 'utf8'));
const types = { '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.png': 'image/png', '.webp': 'image/webp', '.gif': 'image/gif' };

for (const work of catalog.works) {
  const filePath = path.join('public', 'paintings', work.file);
  const body = fs.readFileSync(filePath);
  const type = types[path.extname(work.file).toLowerCase()] || 'application/octet-stream';
  const endpoint = url + '/storage/v1/object/paintings/' + encodeURIComponent(work.file);
  const response = await fetch(endpoint, {
    method: 'POST',
    headers: {
      apikey: key,
      Authorization: 'Bearer ' + key,
      'Content-Type': type,
      'x-upsert': 'true'
    },
    body
  });
  if (!response.ok) {
    console.error(work.file, response.status, await response.text());
    process.exit(1);
  }
  console.log('uploaded', work.file);
}
