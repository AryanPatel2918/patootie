-- Public visitors can read. Only a signed-in Supabase user can add, edit, or delete.
-- Turn off public sign-ups in Authentication so strangers cannot create that user.

create table if not exists public.paintings (
  id text primary key,
  title text not null,
  artist text not null,
  year text not null default '',
  series text not null,
  file text not null,
  description text not null default '',
  selected boolean not null default false
);

alter table public.paintings enable row level security;

drop policy if exists "public can read paintings" on public.paintings;
create policy "public can read paintings"
  on public.paintings
  for select
  to anon, authenticated
  using (true);

insert into public.paintings (id, title, artist, year, series, file, description, selected)
values
  ('macaw', 'Tropical Macaw', 'Drashti', '2023', 'Birds', 'dd-02.jpg', 'A parrot in a sunlit rainforest, painted with vivid realism.', false),
  ('gaze', 'The Gaze', 'Drashti', '', 'Drawing', 'dd-14.jpg', 'A hyper-realistic graphite eye study with a single tear.', true),
  ('shiva-parvati', 'Shiva & Parvati', 'Drashti', '2024', 'Devotion', 'dd-03.jpg', 'The divine couple, drawn in flowing blue and white.', true),
  ('buddha', 'Blue Buddha', 'Drashti', '2022', 'Devotion', 'dd-19.jpg', 'A serene Buddha with bodhi leaves in golden light', true),
  ('orchids', 'Orchids & Red Silk', 'Drashti', '', 'Still life', 'dd-21.jpg', 'A porcelain vase draped in crimson, with white orchids.', true),
  ('vishnu', 'Vishnu Virat Swaroop', 'Drashti', '', 'Devotion', 'dd-20.jpg', 'The cosmic form of Krishna on the field of Kurukshetra.', true),
  ('trees', 'Midnight Trees', 'D&D Art Studio', '2023', 'Pattern', 'dd-15.jpg', 'White scratch-art, ghostly trees against a void.', true),
  ('sitar', 'Ganesha with Sitar', 'Drashti', '2025', 'Devotion', 'dd-16.jpg', 'A musical Ganesha in greens and gold.', true),
  ('cardinals', 'Cardinal Pair', 'Devanshi', '', 'Birds', 'dd-13.jpg', 'Two cardinals on a birch branch in autumn light.', false),
  ('city', 'City in Rain', 'Devanshi', '', 'Drawing', 'dd-12.jpg', 'An abstract cityscape in bold strokes.', false),
  ('ganesha-motion', 'Ganesha in Motion', 'Devanshi', '', 'Devotion', 'dd-17.jpg', 'An abstract Ganesha in bright, moving color.', false),
  ('radha', 'Radha & Krishna', 'D&D Art Studio', '', 'Devotion', 'dd-11.jpg', 'Divine love in bold reds and greys.', false),
  ('fire', 'Shiva — Fire & Bells', 'D&D Art Studio', '', 'Devotion', 'dd-09.jpg', 'Temple bells and sacred flames, Shiva in profile.', false),
  ('portrait', 'Portrait Study', 'Drashti', '', 'Drawing', 'dd-07.jpg', 'An expressive portrait built around warmth.', false),
  ('perspective', 'Two-Point Perspective', 'Drashti', '', 'Drawing', 'dd-22.jpg', 'An architectural pencil study in two-point perspective.', false),
  ('narcissus', 'Narcissus Bloom', 'Drashti', '2025', 'Still life', 'dd-10.jpg', 'A white flower, drawn quietly.', false),
  ('pottery', 'Painted Pottery', 'D&D Art Studio', '', 'Still life', 'dd-01.jpg', 'A hand-painted ceramic vase with a bird, a nest, and a desert.', false),
  ('mirror', 'Rajasthani Mirror Frame', 'D&D Art Studio', '', 'Still life', 'dd-06.jpg', 'A red clay frame with mirror-work and an arch.', false),
  ('koi', 'Koi in Watercolor', 'D&D Art Studio', '', 'Birds', 'dd-04.jpg', 'A fish in translucent watercolor washes.', false),
  ('jungle', 'Jungle Canopy', 'D&D Art Studio', '', 'Birds', 'dd-23.jpg', 'A wildlife scene in a tropical canopy.', false),
  ('feathers', 'Feathered Dreams', 'D&D Art Studio', '', 'Birds', 'dd-24.jpg', 'A study of exotic plumage in jewel tones.', false),
  ('horizon', 'Textured Horizon', 'D&D Art Studio', '', 'Pattern', 'dd-05.jpg', 'A circular relief of layered greens, like rolling fields.', false),
  ('leaves', 'Golden Leaves Triptych', 'D&D Art Studio', '', 'Pattern', 'dd-18.jpg', 'Three panels of golden botanicals on deep teal.', false),
  ('flora', 'Abstract Flora', 'D&D Art Studio', '', 'Pattern', 'dd-25.jpg', 'Botanical forms in soft earth tones.', false),
  ('nature', 'Nature Study', 'D&D Art Studio', '', 'Pattern', 'dd-26.jpg', 'Natural forms in gentle hues.', false),
  ('growth', 'Wild Growth', 'D&D Art Studio', '', 'Pattern', 'dd-27.jpg', 'Botanical texture and earthy pattern.', false),
  ('seed', 'Seed Mandala', 'D&D Art Studio', '', 'Pattern', 'dd-28.jpg', 'Seeds arranged in a circle.', false)
on conflict (id) do update set
  title = excluded.title,
  artist = excluded.artist,
  year = excluded.year,
  series = excluded.series,
  file = excluded.file,
  description = excluded.description,
  selected = excluded.selected;

-- Public file bucket. Visitors can view images. The website cannot upload yet.
insert into storage.buckets (id, name, public)
values ('paintings', 'paintings', true)
on conflict (id) do update set public = excluded.public;

drop policy if exists "public can view painting files" on storage.objects;
create policy "public can view painting files"
  on storage.objects
  for select
  to anon, authenticated
  using (bucket_id = 'paintings');

drop policy if exists "admin can insert paintings" on public.paintings;
create policy "admin can insert paintings"
  on public.paintings
  for insert
  to authenticated
  with check (true);

drop policy if exists "admin can update paintings" on public.paintings;
create policy "admin can update paintings"
  on public.paintings
  for update
  to authenticated
  using (true)
  with check (true);

drop policy if exists "admin can delete paintings" on public.paintings;
create policy "admin can delete paintings"
  on public.paintings
  for delete
  to authenticated
  using (true);

drop policy if exists "admin can upload painting files" on storage.objects;
create policy "admin can upload painting files"
  on storage.objects
  for insert
  to authenticated
  with check (bucket_id = 'paintings');

drop policy if exists "admin can replace painting files" on storage.objects;
create policy "admin can replace painting files"
  on storage.objects
  for update
  to authenticated
  using (bucket_id = 'paintings');

drop policy if exists "admin can delete painting files" on storage.objects;
create policy "admin can delete painting files"
  on storage.objects
  for delete
  to authenticated
  using (bucket_id = 'paintings');
