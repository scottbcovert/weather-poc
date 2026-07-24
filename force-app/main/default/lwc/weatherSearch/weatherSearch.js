import { LightningElement } from 'lwc';
import getCurrentConditions from '@salesforce/apex/WeatherService.getCurrentConditions';

export default class WeatherSearch extends LightningElement {
    zipCode = '';
    conditions;
    error;
    loading = false;

    handleZipChange(event) {
        this.zipCode = event.target.value;
    }

    async handleSearch() {
        this.loading = true;
        this.conditions = undefined;
        this.error = undefined;
        try {
            this.conditions = await getCurrentConditions({ zipCode: this.zipCode });
        } catch (e) {
            this.error = e.body ? e.body.message : e.message;
        } finally {
            this.loading = false;
        }
    }

    get temperatureDisplay() {
        return `${this.conditions.temperature}°${this.conditions.temperatureUnit}`;
    }

    get locationDisplay() {
        return `${this.conditions.city}, ${this.conditions.state}`;
    }
}
