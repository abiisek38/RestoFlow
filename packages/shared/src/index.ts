import { z } from 'zod';

export const organizationSlugSchema = z.string().trim().min(3).max(48).regex(/^[a-z0-9]+(?:-[a-z0-9]+)*$/, 'Use lowercase letters, numbers and hyphens.');
export const createOrganizationSchema = z.object({
  name: z.string().trim().min(2).max(120),
  slug: organizationSlugSchema,
  businessType: z.enum(['restaurant', 'cafe', 'tea_shop', 'bakery', 'fast_food', 'hotel_dining', 'other']),
  locale: z.enum(['en', 'ne']).default('en'),
  currency: z.string().length(3).default('NPR'),
  timezone: z.string().min(1).default('Asia/Kathmandu'),
  firstBranchName: z.string().trim().min(2).max(120).default('Main Branch')
});
export type CreateOrganizationInput = z.infer<typeof createOrganizationSchema>;

export const apiErrorSchema = z.object({ error: z.string(), code: z.string().optional() });
