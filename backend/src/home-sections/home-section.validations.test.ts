import assert from 'node:assert/strict';
import { test } from 'node:test';
import { HomeSectionTypes } from '@/entities/home-section.entity';
import {
  createHomeSectionEntrySchema,
  homeSectionAdminListQuerySchema,
  reorderHomeSectionEntriesSchema,
  toggleHomeSectionEntrySchema,
  updateHomeSectionEntrySchema,
} from './home-section.validations';

const firstId = '507f1f77bcf86cd799439011';
const secondId = '507f1f77bcf86cd799439012';

test('create schema accepts each supported curated section', () => {
  for (const section of Object.values(HomeSectionTypes)) {
    const parsed = createHomeSectionEntrySchema.parse({
      section,
      entityId: firstId,
      order: 2,
      isActive: true,
    });
    assert.equal(parsed.section, section);
    assert.equal(parsed.entityId, firstId);
  }
});

test('create schema rejects unknown sections and invalid entity ids', () => {
  assert.throws(() =>
    createHomeSectionEntrySchema.parse({
      section: 'featured',
      entityId: 'not-an-object-id',
    })
  );
});

test('update schema requires at least one changed field', () => {
  assert.throws(() => updateHomeSectionEntrySchema.parse({}));
  assert.deepEqual(updateHomeSectionEntrySchema.parse({ order: 4 }), {
    order: 4,
  });
});

test('toggle schema requires an explicit boolean state', () => {
  assert.deepEqual(toggleHomeSectionEntrySchema.parse({ isActive: false }), {
    isActive: false,
  });
  assert.throws(() => toggleHomeSectionEntrySchema.parse({}));
});

test('reorder schema rejects duplicate entries', () => {
  assert.throws(() =>
    reorderHomeSectionEntriesSchema.parse({
      items: [
        { id: firstId, order: 0 },
        { id: firstId, order: 1 },
      ],
    })
  );

  const parsed = reorderHomeSectionEntriesSchema.parse({
    items: [
      { id: firstId, order: 1 },
      { id: secondId, order: 0 },
    ],
  });
  assert.equal(parsed.items.length, 2);
});

test('admin list query parses pagination and active filter', () => {
  assert.deepEqual(
    homeSectionAdminListQuerySchema.parse({
      page: '2',
      limit: '25',
      section: HomeSectionTypes.HOT_PICKS,
      isActive: 'false',
    }),
    {
      page: 2,
      limit: 25,
      section: HomeSectionTypes.HOT_PICKS,
      isActive: false,
    }
  );
});
