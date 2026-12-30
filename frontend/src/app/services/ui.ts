import { Injectable, signal } from '@angular/core';

@Injectable({
  providedIn: 'root',
})
export class Ui {
  readonly isLoading = signal(false); //set true if you want to test functionality
  readonly errorMessage = signal<string | null>(null); //instead of null add a error message to test it

  showLoading() {
    this.isLoading.set(true);
  }

  hideLoading() {
    this.isLoading.set(false);
  }

  showError(message: string) {
    this.errorMessage.set(message);
  }

  clearError() {
    this.errorMessage.set(null);
  }
}
