import { Component, inject } from '@angular/core';
import { Ui } from '../../services/ui';

@Component({
  selector: 'app-error-dialog',
  standalone: true,
  templateUrl: './error-dialog.html',
  styleUrl: './error-dialog.css',
})
export class ErrorDialog {
  protected readonly ui = inject(Ui);
}
