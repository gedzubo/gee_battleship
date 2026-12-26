# Remove unused parts and fix CI

Status: resolved

## Why

Everything left should have a reason to be there. Two CI jobs fail today: the gem audit, because of `image_processing`, and the tests, because `db/schema.rb` is missing.

## Done when

- [x] Kamal, Thruster and Docker files, gems and binstubs are gone
- [x] `image_processing` and `jbuilder` are gone, along with the `libvips` install in CI
- [x] `bin/bundler-audit` passes
- [x] `bin/rails db:test:prepare test` passes
