/**
 * ClinicalTrials.gov API v2 Client
 *
 * Fetches clinical trial data from the official ClinicalTrials.gov API
 * Rate limit: ~50 requests per minute per IP
 */

import type { ClinicalTrialsResponse, TrialsQueryParams } from './types';

const BASE_URL = 'https://clinicaltrials.gov/api/v2/studies';

export class ClinicalTrialsClient {
  private requestCount = 0;
  private requestWindowStart = Date.now();
  private readonly MAX_REQUESTS_PER_MINUTE = 45; // Conservative limit

  /**
   * Fetch clinical trials from ClinicalTrials.gov
   */
  async fetchTrials(params: TrialsQueryParams): Promise<ClinicalTrialsResponse> {
    await this.enforceRateLimit();

    const url = this.buildUrl(params);

    try {
      const response = await fetch(url, {
        method: 'GET',
        headers: {
          Accept: 'application/json',
          'User-Agent': 'Mammo.Chat/1.0 (HIPAA-compliant breast cancer navigation)',
        },
      });

      if (!response.ok) {
        throw new Error(`ClinicalTrials.gov API error: ${response.status} ${response.statusText}`);
      }

      const data: ClinicalTrialsResponse = await response.json();
      return data;
    } catch (error) {
      console.error('Error fetching clinical trials:', error);
      throw error;
    }
  }

  /**
   * Fetch all pages of trials matching the query
   */
  async *fetchAllTrials(params: TrialsQueryParams): AsyncGenerator<ClinicalTrialsResponse> {
    let pageToken: string | undefined;
    let hasMore = true;

    while (hasMore) {
      const response = await this.fetchTrials({
        ...params,
        pageToken,
      });

      yield response;

      pageToken = response.nextPageToken;
      hasMore = !!pageToken;
    }
  }

  /**
   * Fetch breast cancer trials updated since a specific date
   */
  async fetchBreastCancerTrialsSince(
    _since: Date,
    status?: string[]
  ): Promise<ClinicalTrialsResponse> {
    // Note: ClinicalTrials.gov API doesn't have a direct "updated since" filter
    // The since parameter is currently unused but kept for future API updates

    const params: TrialsQueryParams = {
      'query.cond': 'breast cancer',
      pageSize: 1000, // Max page size
      countTotal: true,
      // Note: ClinicalTrials.gov API doesn't have a direct "updated since" filter
      // We'll need to fetch and filter by lastUpdatePostDateStruct
    };

    if (status && status.length > 0) {
      params['filter.overallStatus'] = status;
    }

    return this.fetchTrials(params);
  }

  /**
   * Fetch trials by NCT IDs
   */
  async fetchTrialsByIds(nctIds: string[]): Promise<ClinicalTrialsResponse> {
    const params: TrialsQueryParams = {
      'filter.ids': nctIds.join(','),
      pageSize: Math.min(nctIds.length, 1000),
    };

    return this.fetchTrials(params);
  }

  /**
   * Build URL with query parameters
   */
  private buildUrl(params: TrialsQueryParams): string {
    const url = new URL(BASE_URL);

    Object.entries(params).forEach(([key, value]) => {
      if (value !== undefined && value !== null) {
        if (Array.isArray(value)) {
          // Handle array parameters (e.g., multiple statuses)
          value.forEach(v => url.searchParams.append(key, String(v)));
        } else {
          url.searchParams.set(key, String(value));
        }
      }
    });

    return url.toString();
  }

  /**
   * Rate limiting to avoid hitting API limits (50 req/min)
   */
  private async enforceRateLimit(): Promise<void> {
    const now = Date.now();
    const windowElapsed = now - this.requestWindowStart;

    // Reset counter if window has passed (1 minute)
    if (windowElapsed >= 60000) {
      this.requestCount = 0;
      this.requestWindowStart = now;
      return;
    }

    // If we've hit the limit, wait until the window resets
    if (this.requestCount >= this.MAX_REQUESTS_PER_MINUTE) {
      const waitTime = 60000 - windowElapsed;
      console.log(`Rate limit reached. Waiting ${Math.ceil(waitTime / 1000)}s...`);
      await this.sleep(waitTime);
      this.requestCount = 0;
      this.requestWindowStart = Date.now();
    }

    this.requestCount++;
  }

  /**
   * Sleep utility
   */
  private sleep(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }
}

// Singleton instance
export const clinicalTrialsClient = new ClinicalTrialsClient();
