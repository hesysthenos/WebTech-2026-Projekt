import { Component, signal } from '@angular/core';
import { RouterLink, RouterLinkActive } from '@angular/router';

@Component({
  selector: 'app-navbar',
  standalone: true,
  imports: [RouterLink, RouterLinkActive],
  templateUrl: './navbar.html',
  styleUrl: './navbar.css',
})
export class NavbarComponent {
  menuOpen = signal(false);

  // Placeholder until AUth-Service impl.
  user = signal<{ name: string; role: string } | null>({
    name: 'Mia Leitner',
    role: 'CLIENT',
  });

  toggleMenu() {
    this.menuOpen.update((open) => !open);
  }

  logout() {
    this.user.set(null);
  }
}
