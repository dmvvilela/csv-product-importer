import { Injectable, Logger } from '@nestjs/common';
import { EXCHANGE_RATE_BASE_URL, TARGET_CURRENCIES } from './uploads.constants';

@Injectable()
export class ExchangeRatesService {
  private readonly logger = new Logger(ExchangeRatesService.name);

  async fetchRates(baseCurrency = 'usd'): Promise<Record<string, number>> {
    const url = `${EXCHANGE_RATE_BASE_URL}/${baseCurrency}.json`;

    try {
      const response = await fetch(url);

      if (!response.ok) {
        throw new Error(`Exchange rate API responded with ${response.status}`);
      }

      const data = (await response.json()) as Record<
        string,
        Record<string, number>
      >;
      const rates = data[baseCurrency];

      if (!rates) {
        throw new Error('Unexpected exchange rate API response format');
      }

      const filtered: Record<string, number> = {};
      for (const currency of TARGET_CURRENCIES) {
        if (rates[currency] !== undefined) {
          filtered[currency] = rates[currency];
        }
      }

      this.logger.log(
        `Fetched exchange rates for ${Object.keys(filtered).length} currencies`,
      );
      return filtered;
    } catch (error) {
      this.logger.error('Failed to fetch exchange rates', error);
      throw error;
    }
  }
}
