import { Component, signal } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { NavbarComponent } from './components/navbar/navbar';
import { LoadingSpinner } from './components/loading-spinner/loading-spinner';
import { ErrorDialog } from './components/error-dialog/error-dialog';

@Component({
  selector: 'app-root',
  imports: [RouterOutlet, NavbarComponent, LoadingSpinner, ErrorDialog],
  templateUrl: './app.html',
  styleUrl: './app.css',
})
export class App {
  protected readonly title = signal('frontend');
}
