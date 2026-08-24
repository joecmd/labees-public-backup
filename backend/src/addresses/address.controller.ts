import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import type { Response } from 'express';
import {
  AddressParamsRequest,
  CreateAddressRequest,
  UpdateAddressRequest,
} from './address.models';
import { addressService } from './address.service';

// Admin param types — userId comes from the path, addressId optionally too
type AdminAddressUserParams = { userId: string };
type AdminAddressParams = { userId: string; addressId: string };

class AddressController {
  async getAddresses(req: AuthenticatedRequest, res: Response) {
    try {
      const result = await addressService.getUserAddresses(req.user!.id);
      res.status(200).json({ success: true, data: result.addresses });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }

  async getAddress(
    req: AuthenticatedRequest & { params: AddressParamsRequest },
    res: Response
  ) {
    try {
      const address = await addressService.getAddressById(
        req.params.addressId,
        req.user!.id
      );
      if (!address) {
        return res.status(404).json({
          success: false,
          error: 'Address not found',
        });
      }
      res.status(200).json({ success: true, data: { address } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }

  async createAddress(
    req: AuthenticatedRequest & { body: CreateAddressRequest },
    res: Response
  ) {
    try {
      const address = await addressService.createAddress(
        req.user!.id,
        req.body
      );
      res.status(201).json({ success: true, data: { address } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }

  async updateAddress(
    req: AuthenticatedRequest & {
      params: AddressParamsRequest;
      body: UpdateAddressRequest;
    },
    res: Response
  ) {
    try {
      const address = await addressService.updateAddress(
        req.params.addressId,
        req.user!.id,
        req.body
      );
      if (!address) {
        return res.status(404).json({
          success: false,
          error: 'Address not found',
        });
      }
      res.status(200).json({ success: true, data: { address } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }

  async deleteAddress(
    req: AuthenticatedRequest & { params: AddressParamsRequest },
    res: Response
  ) {
    try {
      const deleted = await addressService.deleteAddress(
        req.params.addressId,
        req.user!.id
      );
      if (!deleted) {
        return res.status(404).json({
          success: false,
          error: 'Address not found',
        });
      }
      res.status(200).json({
        success: true,
        message: 'Address deleted successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      res.status(500).json({ success: false, error: errorMessage });
    }
  }

  async adminGetAddresses(
    req: AuthenticatedRequest & { params: AdminAddressUserParams },
    res: Response
  ) {
    try {
      const result = await addressService.getAddressesByUserId(
        req.params.userId
      );
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async adminGetAddress(
    req: AuthenticatedRequest & { params: AdminAddressParams },
    res: Response
  ) {
    try {
      const address = await addressService.getAddressByIdForUser(
        req.params.addressId,
        req.params.userId
      );
      if (!address) {
        return res
          .status(404)
          .json({ success: false, error: 'Address not found' });
      }
      res.status(200).json({ success: true, data: { address } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async adminCreateAddress(
    req: AuthenticatedRequest & {
      params: AdminAddressUserParams;
      body: CreateAddressRequest;
    },
    res: Response
  ) {
    try {
      const address = await addressService.createAddressForUser(
        req.params.userId,
        req.body
      );
      res.status(201).json({ success: true, data: { address } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async adminUpdateAddress(
    req: AuthenticatedRequest & {
      params: AdminAddressParams;
      body: UpdateAddressRequest;
    },
    res: Response
  ) {
    try {
      const address = await addressService.updateAddressForUser(
        req.params.addressId,
        req.params.userId,
        req.body
      );
      if (!address) {
        return res
          .status(404)
          .json({ success: false, error: 'Address not found' });
      }
      res.status(200).json({ success: true, data: { address } });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }

  async adminDeleteAddress(
    req: AuthenticatedRequest & { params: AdminAddressParams },
    res: Response
  ) {
    try {
      const deleted = await addressService.deleteAddressForUser(
        req.params.addressId,
        req.params.userId
      );
      if (!deleted) {
        return res
          .status(404)
          .json({ success: false, error: 'Address not found' });
      }
      res.status(200).json({
        success: true,
        message: 'Address deleted successfully',
      });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, error: errorMessage });
    }
  }
}

export const addressController = new AddressController();
