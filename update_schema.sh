#!/bin/bash
set -e

#https://github.com/hasura/graphql-engine-docs/blob/master/graphql/manual/schema/export-graphql-schema.rst

source .secrets
gq https://natural-vervet-96.hasura.app/v1/graphql/ -H "x-hasura-admin-secret:${X_HASURA_ADMIN_SECRET}" -H "x-hasura-role:admin" --introspect > lib/db/schemas/schema.graphql