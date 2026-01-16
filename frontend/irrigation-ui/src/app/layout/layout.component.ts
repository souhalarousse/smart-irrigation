import { Component } from '@angular/core';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { NgFor } from '@angular/common';

@Component({
    selector: 'app-layout',
    standalone: true,
    imports: [RouterOutlet, RouterLink, RouterLinkActive, NgFor],
    templateUrl: './layout.component.html',
    styleUrls: ['./layout.component.css']
})
export class LayoutComponent {
    navItems = [
        { label: 'Dashboard', icon: '📊', path: '/dashboard' },
        { label: 'Capteurs', icon: '🛰️', path: '/capteurs' },
        { label: 'Mesures', icon: '📈', path: '/mesures' },
        { label: 'Parcelles', icon: '🌾', path: '/parcelles' },
        { label: 'Irrigation', icon: '💧', path: '/irrigation' },
    ];
}
