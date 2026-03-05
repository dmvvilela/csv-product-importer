import { Controller, Delete, Get, HttpCode, Query } from '@nestjs/common';
import { ProductsService } from './products.service';
import { ProductsQueryDto } from './products.query.dto';

@Controller('products')
export class ProductsController {
  constructor(private readonly productsService: ProductsService) {}

  @Get()
  findAll(@Query() query: ProductsQueryDto) {
    return this.productsService.findAll(query);
  }

  @Delete()
  @HttpCode(204)
  async reset(): Promise<void> {
    await this.productsService.reset();
  }
}
