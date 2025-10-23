// Mock promotion data for testing Button SDK functionality
// Based on expo-button-sdk structure

export interface Promotion {
  id: string;
  couponCode: string;
  description: string;
  endsAt: string;
  startsAt: string;
}

export interface PromotionData {
  merchantName: string;
  rewardText: string;
  featuredPromotion: Promotion;
  promotions: Promotion[];
}

export const MOCK_PROMOTION_DATA: PromotionData = {
  merchantName: 'Sample Store',
  rewardText: '2% Cashback',
  featuredPromotion: {
    id: '9482',
    couponCode: '',
    description: 'THIS WEEK! Take 20% off Sitewide 4% Cashback',
    endsAt: '2025-09-21T03:59:00Z',
    startsAt: '2025-07-11T17:00:00Z',
  },
  promotions: [
    {
      id: '1234',
      couponCode: 'SAVE15',
      description: 'Summer Clearance Sale! Save 15% on all items + 2% Cashback',
      endsAt: '2025-07-31T23:59:59Z',
      startsAt: '2025-07-01T00:00:00Z',
    },
    {
      id: '5678',
      couponCode: '',
      description: 'New Customer Special: 10% off first order + 1.5% Cashback',
      endsAt: '2025-12-31T23:59:59Z',
      startsAt: '2025-07-01T00:00:00Z',
    },
    {
      id: '9101',
      couponCode: 'WEEKEND20',
      description: 'Weekend Flash Sale! 20% off select items + 3% Cashback',
      endsAt: '2025-07-07T23:59:59Z',
      startsAt: '2025-07-05T00:00:00Z',
    },
    {
      id: '1121',
      couponCode: 'BULK10',
      description: 'Buy 3+ items and save 10% + 2% Cashback',
      endsAt: '2025-07-31T23:59:59Z',
      startsAt: '2025-07-01T00:00:00Z',
    },
    {
      id: '3141',
      couponCode: '',
      description: 'Free shipping on orders over $50 + 1% Cashback',
      endsAt: '2025-08-31T23:59:59Z',
      startsAt: '2025-07-01T00:00:00Z',
    },
    {
      id: '5161',
      couponCode: 'VIP25',
      description: 'VIP Member Exclusive: 25% off + 4% Cashback',
      endsAt: '2025-07-15T23:59:59Z',
      startsAt: '2025-07-01T00:00:00Z',
    },
    {
      id: '7181',
      couponCode: 'CLEARANCE50',
      description: 'End of Season: Up to 50% off + 2.5% Cashback',
      endsAt: '2025-07-31T23:59:59Z',
      startsAt: '2025-07-20T00:00:00Z',
    },
    {
      id: '9202',
      couponCode: 'APPFIRST',
      description: 'First App Order: $10 off $30+ + 3% Cashback',
      endsAt: '2025-12-31T23:59:59Z',
      startsAt: '2025-07-01T00:00:00Z',
    },
  ],
};
