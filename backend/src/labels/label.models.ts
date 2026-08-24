export type LabelResponse = {
  id: string;
  name: string;
  createdAt: string;
  updatedAt: string;
};

export type CreateLabelRequest = {
  name: string;
};

export type UpdateLabelRequest = {
  name?: string;
};
