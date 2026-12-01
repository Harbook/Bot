"""Pydantic models for the API."""

from pydantic import BaseModel, Field


class ItemCreate(BaseModel):
    """Model for creating a new item."""

    name: str = Field(..., min_length=1, max_length=100, description="Item name")
    description: str | None = Field(None, max_length=500, description="Item description")
    price: float = Field(..., gt=0, description="Item price")


class Item(BaseModel):
    """Model for an item."""

    id: int = Field(..., description="Item ID")
    name: str = Field(..., description="Item name")
    description: str | None = Field(None, description="Item description")
    price: float = Field(..., description="Item price")

    class Config:
        """Pydantic configuration."""

        json_schema_extra = {
            "example": {
                "id": 1,
                "name": "Example Item",
                "description": "This is an example item",
                "price": 99.99,
            }
        }