import { AddressModel } from '@/entities/address.entity';
import logger from '@/lib/logger';
import mongoose from 'mongoose';
import {
  AddressListResponse,
  AddressResponse,
  CreateAddressRequest,
  UpdateAddressRequest,
} from './address.models';

class AddressService {
  async getUserAddresses(userId: string): Promise<AddressListResponse> {
    const addresses = await AddressModel.find({
      user: new mongoose.Types.ObjectId(userId),
    })
      .sort({ isDefault: -1, createdAt: -1 })
      .lean();

    return {
      addresses: addresses.map(address => this.toResponse(address)),
    };
  }

  async getAddressById(
    addressId: string,
    userId: string
  ): Promise<AddressResponse | null> {
    const address = await AddressModel.findOne({
      _id: addressId,
      user: new mongoose.Types.ObjectId(userId),
    }).lean();

    if (!address) return null;
    return this.toResponse(address);
  }

  async createAddress(
    userId: string,
    data: CreateAddressRequest
  ): Promise<AddressResponse> {
    // If this is set as default, unset other defaults
    if (data.isDefault) {
      await AddressModel.updateMany(
        { user: new mongoose.Types.ObjectId(userId) },
        { isDefault: false }
      );
    }

    const address = new AddressModel({
      user: new mongoose.Types.ObjectId(userId),
      city: data.city,
      street: data.street,
      buildingNumber: data.buildingNumber,
      floor: data.floor,
      isDefault: data.isDefault ?? false,
      coordinates: data.coordinates,
      zone: data.zone,
      apartmentNumber: data.apartmentNumber,
      landmarks: data.landmarks,
      propertyType: data.propertyType,
      label: data.label,
      district: data.district,
      country: data.country,
      area: data.area,
      directions: data.directions,
      fullName: data.fullName,
      phone: data.phone,
    });

    await address.save();
    logger.info(`Address created for user ${userId}: ${address.id}`);
    return this.toResponse(address.toObject());
  }

  async updateAddress(
    addressId: string,
    userId: string,
    data: UpdateAddressRequest
  ): Promise<AddressResponse | null> {
    // If setting as default, unset other defaults first
    if (data.isDefault) {
      await AddressModel.updateMany(
        { user: new mongoose.Types.ObjectId(userId), _id: { $ne: addressId } },
        { isDefault: false }
      );
    }

    const address = await AddressModel.findOneAndUpdate(
      { _id: addressId, user: new mongoose.Types.ObjectId(userId) },
      this.buildUpdateDocument(data),
      { new: true }
    ).lean();

    if (!address) return null;
    logger.info(`Address updated: ${addressId}`);
    return this.toResponse(address);
  }

  async deleteAddress(addressId: string, userId: string): Promise<boolean> {
    const result = await AddressModel.findOneAndDelete({
      _id: addressId,
      user: new mongoose.Types.ObjectId(userId),
    });

    if (result) {
      logger.info(`Address deleted: ${addressId}`);
      return true;
    }
    return false;
  }

  // ─── Admin-scoped methods (operate on any user's addresses by userId) ──────

  async getAddressesByUserId(userId: string): Promise<AddressListResponse> {
    const addresses = await AddressModel.find({
      user: new mongoose.Types.ObjectId(userId),
    })
      .sort({ isDefault: -1, createdAt: -1 })
      .lean();

    return {
      addresses: addresses.map(address => this.toResponse(address)),
    };
  }

  async getAddressByIdForUser(
    addressId: string,
    userId: string
  ): Promise<AddressResponse | null> {
    const address = await AddressModel.findOne({
      _id: addressId,
      user: new mongoose.Types.ObjectId(userId),
    }).lean();

    if (!address) return null;
    return this.toResponse(address);
  }

  async createAddressForUser(
    userId: string,
    data: CreateAddressRequest
  ): Promise<AddressResponse> {
    if (data.isDefault) {
      await AddressModel.updateMany(
        { user: new mongoose.Types.ObjectId(userId) },
        { isDefault: false }
      );
    }

    const address = new AddressModel({
      user: new mongoose.Types.ObjectId(userId),
      city: data.city,
      street: data.street,
      buildingNumber: data.buildingNumber,
      floor: data.floor,
      isDefault: data.isDefault ?? false,
      coordinates: data.coordinates,
      zone: data.zone,
      apartmentNumber: data.apartmentNumber,
      landmarks: data.landmarks,
      propertyType: data.propertyType,
      label: data.label,
      district: data.district,
      country: data.country,
      area: data.area,
      directions: data.directions,
      fullName: data.fullName,
      phone: data.phone,
    });

    await address.save();
    logger.info(`Admin created address for user ${userId}: ${address.id}`);
    return this.toResponse(address.toObject());
  }

  async updateAddressForUser(
    addressId: string,
    userId: string,
    data: UpdateAddressRequest
  ): Promise<AddressResponse | null> {
    if (data.isDefault) {
      await AddressModel.updateMany(
        { user: new mongoose.Types.ObjectId(userId), _id: { $ne: addressId } },
        { isDefault: false }
      );
    }

    const address = await AddressModel.findOneAndUpdate(
      { _id: addressId, user: new mongoose.Types.ObjectId(userId) },
      this.buildUpdateDocument(data),
      { new: true }
    ).lean();

    if (!address) return null;
    logger.info(`Admin updated address: ${addressId} for user ${userId}`);
    return this.toResponse(address);
  }

  async deleteAddressForUser(
    addressId: string,
    userId: string
  ): Promise<boolean> {
    const result = await AddressModel.findOneAndDelete({
      _id: addressId,
      user: new mongoose.Types.ObjectId(userId),
    });

    if (result) {
      logger.info(`Admin deleted address: ${addressId} for user ${userId}`);
      return true;
    }
    return false;
  }

  private toResponse(address: Record<string, unknown>): AddressResponse {
    const coordinates = address.coordinates as
      | { lat: number; lng: number }
      | undefined;
    return {
      id: String(address._id),
      city: address.city as string | undefined,
      street: address.street as string | undefined,
      buildingNumber: address.buildingNumber as string | undefined,
      floor: address.floor as string,
      isDefault: address.isDefault as boolean,
      coordinates:
        coordinates && coordinates.lat != null && coordinates.lng != null
          ? { lat: coordinates.lat, lng: coordinates.lng }
          : undefined,
      zone: address.zone as string | undefined,
      apartmentNumber: address.apartmentNumber as string | undefined,
      landmarks: address.landmarks as string | undefined,
      propertyType: address.propertyType as AddressResponse['propertyType'],
      label: address.label as string | undefined,
      district: address.district as string | undefined,
      country: address.country as string | undefined,
      area: address.area as string | undefined,
      directions: address.directions as string | undefined,
      fullName: address.fullName as string | undefined,
      phone: address.phone as string | undefined,
    };
  }

  private buildUpdateDocument(
    data: UpdateAddressRequest
  ): Record<string, unknown> {
    const values = { ...data } as Record<string, unknown>;
    const unset: Record<string, 1> = {};

    for (const field of ['buildingNumber', 'floor', 'directions'] as const) {
      if (values[field] === null || values[field] === '') {
        delete values[field];
        unset[field] = 1;
      }
    }

    return Object.keys(unset).length > 0
      ? { $set: values, $unset: unset }
      : values;
  }
}

export const addressService = new AddressService();
