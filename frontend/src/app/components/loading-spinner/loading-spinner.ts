import { Component, inject } from '@angular/core';
import { Ui } from '../../services/ui';

@Component({
  selector: 'app-loading-spinner',
  standalone: true,
  templateUrl: './loading-spinner.html',
  styleUrl: './loading-spinner.css',
})
export class LoadingSpinner {
  protected readonly ui = inject(Ui);
}
