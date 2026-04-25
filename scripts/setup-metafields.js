#!/usr/bin/env node
/**
 * Înregistrează definițiile de metafield-uri bijuteria în Shopify Admin.
 * Rulează o singură dată după instalarea temei.
 *
 * Utilizare:
 *   SHOPIFY_STORE=your-store.myshopify.com SHOPIFY_TOKEN=shpat_xxx node scripts/setup-metafields.js
 */

const STORE = process.env.SHOPIFY_STORE;
const TOKEN = process.env.SHOPIFY_TOKEN;

if (!STORE || !TOKEN) {
  console.error('Lipsesc variabilele de mediu SHOPIFY_STORE și SHOPIFY_TOKEN');
  process.exit(1);
}

const definitions = [
  { name: 'Lungime colier',         key: 'lungime_colier',    type: 'single_line_text_field' },
  { name: 'Lungime franjuri',       key: 'lungime_franjuri',  type: 'single_line_text_field' },
  { name: 'Nr. șiruri ametist',     key: 'nr_siruri',         type: 'single_line_text_field' },
  { name: 'Metal',                  key: 'metal',             type: 'single_line_text_field' },
  { name: 'Închizătoare',           key: 'inchizatoare',      type: 'single_line_text_field' },
  { name: 'Disponibilitate',        key: 'disponibilitate',   type: 'single_line_text_field' },
  { name: 'Curățare',               key: 'curatare',          type: 'single_line_text_field' },
  { name: 'Depozitare',             key: 'depozitare',        type: 'single_line_text_field' },
  { name: 'Evitați',                key: 'evitati',           type: 'single_line_text_field' },
  { name: 'Certificat autenticitate', key: 'certificat',      type: 'single_line_text_field' },
  { name: 'Ambalaj cadou',          key: 'ambalaj',           type: 'single_line_text_field' },
  { name: 'Livrare',                key: 'livrare',           type: 'single_line_text_field' },
  { name: 'Culoare accent',         key: 'accent_color',      type: 'color' },
  { name: 'Culoare accent deschis', key: 'accent_color_light', type: 'color' },
];

const GRAPHQL_URL = `https://${STORE}/admin/api/2024-01/graphql.json`;

async function createDefinition(def) {
  const mutation = `
    mutation CreateMetafieldDefinition($definition: MetafieldDefinitionInput!) {
      metafieldDefinitionCreate(definition: $definition) {
        createdDefinition { id name key namespace }
        userErrors { field message }
      }
    }
  `;

  const variables = {
    definition: {
      name: def.name,
      namespace: 'bijuteria',
      key: def.key,
      type: def.type,
      ownerType: 'PRODUCT',
    },
  };

  const res = await fetch(GRAPHQL_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'X-Shopify-Access-Token': TOKEN,
    },
    body: JSON.stringify({ query: mutation, variables }),
  });

  const { data } = await res.json();
  const result = data?.metafieldDefinitionCreate;

  if (result?.userErrors?.length) {
    const msg = result.userErrors.map(e => e.message).join(', ');
    console.warn(`  ⚠  ${def.key}: ${msg}`);
  } else {
    console.log(`  ✓  ${def.key} creat`);
  }
}

(async () => {
  console.log(`Înregistrare metafield-uri bijuteria pe ${STORE}...\n`);
  for (const def of definitions) {
    await createDefinition(def);
  }
  console.log('\nGata. Metafield-urile apar acum în Admin → Produse → <produs> → Date personalizate.');
})();
