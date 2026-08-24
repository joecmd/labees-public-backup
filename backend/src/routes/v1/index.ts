import addressRoutes from '@/addresses/address.routes';
import adminRoutes from '@/admins/admin.routes';
import bannerRoutes from '@/banners/banner.routes';
import brandRoutes from '@/brands/brand.routes';
import couponRoutes from '@/coupons/coupon.routes';
import cartRoutes from '@/cart/cart.routes';
import categoryRoutes from '@/categories/category.routes';
import checkoutRoutes from '@/checkout/checkout.routes';
import geocodingRoutes from '@/geocoding/geocoding.routes';
import helpRoutes from '@/help/help.routes';
import homeSectionRoutes from '@/home-sections/home-section.routes';
import labelRoutes from '@/labels/label.routes';
import notificationRoutes from '@/notifications/notification.routes';
import orderRoutes from '@/orders/order.routes';
import paymentRoutes from '@/payment/payment.routes';
import productRoutes from '@/products/product.routes';
import searchRoutes from '@/search/search.routes';
import uploadRoutes from '@/uploads/upload.routes';
import userRoutes from '@/users/user.routes';
import settlementRoutes from '@/settlements/settlement.routes';
import vendorDashboardRoutes from '@/vendor-dashboard/vendor-dashboard.routes';
import authRoutes from '@auth/auth.routes';
import filesRoutes from '@file/file.routes';
import fashionInteractionRoutes from '@/fashion-interactions/fashion-interaction.routes';
import {
  vendorInvitationAdminRoutes,
  vendorInvitationPublicRoutes,
} from '@/vendor-invitations/vendor-invitation.routes';
import {
  vendorApplicationAdminRoutes,
  vendorApplicationPublicRoutes,
} from '@/vendor-applications/vendor-application.routes';
import { Router } from 'express';
const v1Router = Router();

// Mount all v1 routes
v1Router.use('/auth', authRoutes);
v1Router.use('/users', userRoutes);
v1Router.use('/files', filesRoutes);
v1Router.use('/categories', categoryRoutes);
v1Router.use('/products', productRoutes);
v1Router.use('/admin', adminRoutes);
v1Router.use('/brands', brandRoutes);
v1Router.use('/search', searchRoutes);
v1Router.use('/geocoding', geocodingRoutes);
v1Router.use('/uploads', uploadRoutes);
v1Router.use('/cart', cartRoutes);
v1Router.use('/checkout', checkoutRoutes);
v1Router.use('/help', helpRoutes);
v1Router.use('/home-sections', homeSectionRoutes);
v1Router.use('/notifications', notificationRoutes);
v1Router.use('/fashion-interactions', fashionInteractionRoutes);
v1Router.use('/orders', orderRoutes);
v1Router.use('/payments', paymentRoutes);
v1Router.use('/banners', bannerRoutes);
v1Router.use('/addresses', addressRoutes);
v1Router.use('/coupons', couponRoutes);
v1Router.use('/labels', labelRoutes);
v1Router.use('/vendor/dashboard', vendorDashboardRoutes);
v1Router.use('/admin/settlements', settlementRoutes);
v1Router.use('/admin/vendor-invitations', vendorInvitationAdminRoutes);
v1Router.use('/vendor-invitations', vendorInvitationPublicRoutes);
v1Router.use('/admin/vendor-applications', vendorApplicationAdminRoutes);
v1Router.use('/vendor-applications', vendorApplicationPublicRoutes);

export default v1Router;
