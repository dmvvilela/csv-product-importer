import { Controller, Get, Query } from '@nestjs/common';
import { ProductsService } from './products.service';
import { ProductsQueryDto } from './products.query.dto';

@Controller('products')
export class ProductsController {
  constructor(private readonly productsService: ProductsService) {}

  @Get()
  findAll(@Query() query: ProductsQueryDto) {
    return this.productsService.findAll(query);
  }
}
