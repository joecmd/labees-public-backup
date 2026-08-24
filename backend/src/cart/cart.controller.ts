import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import type { Response } from 'express';
import { CartMapper } from './cart.mapper';
import type {
  AddToCartRequest,
  CartItemParams,
  UpdateCartItemRequest,
} from './cart.models';
import { cartService } from './cart.service';
import { SystemSettingsModel } from '@/entities/system-settings.entity';

async function getPlatformPricingSettings() {
  const settings = await SystemSettingsModel.findOne({ key: 'platform' })
    .select({ shippingFee: 1 })
    .lean<{
      shippingFee: number;
    } | null>();
  return {
    shippingFee: settings?.shippingFee ?? 0,
  };
}

class CartController {
  /**
   * GET /cart - Get user's cart grouped by brand
   */
  async getCart(req: AuthenticatedRequest, res: Response) {
    try {
      const customerId = req.user!.id;
      const locale = req.locale || 'en';
      const cart = await cartService.getCart(customerId);
      const settings = await getPlatformPricingSettings();

      if (!cart || cart.items.length === 0) {
        return res.status(200).json({
          success: true,
          data: {
            cartId: null,
            brandGroups: [],
            summary: {
              totalBrands: 0,
              totalItems: 0,
              grandTotal: 0,
              priceChangesDetected: false,
            },
          },
        });
      }

      const response = CartMapper.toGroupedResponse(
        cart as never,
        locale,
        settings
      );
      res.status(200).json({ success: true, data: response });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /**
   * POST /cart/items - Add item to cart
   */
  async addItem(
    req: AuthenticatedRequest & { body: AddToCartRequest },
    res: Response
  ) {
    try {
      const customerId = req.user!.id;
      const { productId, variantIndex, quantity, measurements } = req.body;

      const cart = await cartService.addItem(
        customerId,
        productId,
        quantity,
        variantIndex,
        measurements
      );

      const summary = CartMapper.toSummary(cart as never);

      // Return the exact line that was added (or merged). The customer app
      // uses its stable item id so subsequent +/- taps can PATCH the cart
      // immediately instead of requiring another "Add to cart" press.
      const addedItem = [
        ...(
          cart as {
            items: Array<{
              product:
                | { _id?: { toString(): string } }
                | { toString(): string };
              variantIndex?: number;
            }>;
          }
        ).items,
      ]
        .reverse()
        .find(item => {
          const populatedProduct = item.product as {
            _id?: { toString(): string };
          };
          const itemProductId =
            populatedProduct._id?.toString() ?? item.product.toString();
          return (
            itemProductId === productId && item.variantIndex === variantIndex
          );
        });
      const itemResponse = addedItem
        ? CartMapper.toCartItemResponse(addedItem as never, req.locale || 'en')
        : null;

      res.status(201).json({
        success: true,
        message: 'Item added to cart',
        data: {
          cartId: (cart as { _id: { toString(): string } })._id.toString(),
          item: itemResponse,
          cartSummary: summary,
        },
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /**
   * POST /cart/merge - Merge a guest's local cart into the user's cart on login
   * (Stage 2.5). Returns the merged cart in the same grouped shape as GET /cart,
   * plus any items skipped (out of stock / removed).
   */
  async mergeCart(
    req: AuthenticatedRequest & {
      body: {
        items: Array<{
          productId: string;
          variantIndex?: number;
          quantity: number;
          measurements?: {
            values: Record<string, string>;
            notes?: string;
          };
        }>;
      };
    },
    res: Response
  ) {
    try {
      const customerId = req.user!.id;
      const locale = req.locale || 'en';
      const { cart, skipped } = await cartService.mergeGuestCart(
        customerId,
        req.body.items
      );
      const settings = await getPlatformPricingSettings();

      const response =
        !cart || cart.items.length === 0
          ? {
              cartId: null,
              brandGroups: [],
              summary: {
                totalBrands: 0,
                totalItems: 0,
                grandTotal: 0,
                priceChangesDetected: false,
              },
            }
          : CartMapper.toGroupedResponse(cart as never, locale, settings);

      res.status(200).json({
        success: true,
        message: 'Cart merged',
        data: { ...response, skipped },
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /**
   * PATCH /cart/items/:itemId - Update item quantity
   */
  async updateItem(
    req: AuthenticatedRequest & {
      params: CartItemParams;
      body: UpdateCartItemRequest;
    },
    res: Response
  ) {
    try {
      const customerId = req.user!.id;
      const locale = req.locale || 'en';
      const { itemId } = req.params;
      const { quantity } = req.body;

      const cart = await cartService.updateItemQuantity(
        customerId,
        itemId,
        quantity
      );

      // Find the updated item and transform it
      const updatedItem = (
        cart as { items: Array<{ _id: { toString(): string } }> }
      ).items.find(i => i._id.toString() === itemId);
      const itemResponse = updatedItem
        ? CartMapper.toCartItemResponse(updatedItem as never, locale)
        : null;

      const summary = CartMapper.toSummary(cart as never);

      res.status(200).json({
        success: true,
        message: 'Cart item updated',
        data: { item: itemResponse, cartSummary: summary },
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /**
   * DELETE /cart/items/:itemId - Remove item from cart
   */
  async removeItem(
    req: AuthenticatedRequest & { params: CartItemParams },
    res: Response
  ) {
    try {
      const customerId = req.user!.id;
      const { itemId } = req.params;

      const cart = await cartService.removeItem(customerId, itemId);

      const summary = cart
        ? CartMapper.toSummary(cart as never)
        : { totalItems: 0, grandTotal: 0 };

      res.status(200).json({
        success: true,
        message: 'Item removed from cart',
        data: { cartSummary: summary },
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  /**
   * DELETE /cart - Clear entire cart
   */
  async clearCart(req: AuthenticatedRequest, res: Response) {
    try {
      const customerId = req.user!.id;
      await cartService.clearCart(customerId);

      res.status(200).json({
        success: true,
        message: 'Cart cleared',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }
}

export const cartController = new CartController();
