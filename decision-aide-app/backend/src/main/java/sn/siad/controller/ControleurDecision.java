package sn.siad.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import sn.siad.model.Decision;
import sn.siad.service.ServiceDecision;

import java.util.List;
import java.util.Optional;

@RestController
@RequestMapping("/api/public/decisions-publiees")
class ControleurDecisionPubliee {
    private final ServiceDecision service;

    public ControleurDecisionPubliee(ServiceDecision service) { this.service = service; }

    @GetMapping
    public List<Decision> listerPubliees() { return service.listerPubliees(); }
}

@RestController
@RequestMapping("/api/decisions")
public class ControleurDecision {
    private final ServiceDecision service;

    public ControleurDecision(ServiceDecision service) { this.service = service; }

    @GetMapping
    public List<Decision> lister() { return service.lister(); }

    @PostMapping
    @PreAuthorize("hasRole('MINISTERE')")
    public ResponseEntity<Decision> creer(@RequestBody Decision d) {
        return ResponseEntity.status(201).body(service.creer(d));
    }

    @GetMapping("/{id}")
    public ResponseEntity<Decision> lire(@PathVariable Long id) {
        Optional<Decision> opt = service.trouverParId(id);
        return opt.map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('MINISTERE')")
    public ResponseEntity<Decision> mettreAJour(@PathVariable Long id, @RequestBody Decision d) {
        Optional<Decision> opt = service.trouverParId(id);
        if (opt.isEmpty()) return ResponseEntity.notFound().build();
        Decision existant = opt.get();
        if (d.getTitre() != null) existant.setTitre(d.getTitre());
        if (d.getContenu() != null) existant.setContenu(d.getContenu());
        existant.setPublie(d.isPublie());
        return ResponseEntity.ok(service.creer(existant));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('MINISTERE')")
    public ResponseEntity<Void> supprimer(@PathVariable Long id) {
        if (service.trouverParId(id).isEmpty()) return ResponseEntity.notFound().build();
        service.supprimer(id);
        return ResponseEntity.noContent().build();
    }

    @PatchMapping("/{id}/publication")
    @PreAuthorize("hasRole('MINISTERE')")
    public ResponseEntity<Decision> publier(@PathVariable Long id, @RequestParam boolean publie) {
        return service.lister().stream().filter(dec -> dec.getId().equals(id)).findFirst()
                .map(dec -> { dec.setPublie(publie); return ResponseEntity.ok(service.creer(dec)); })
                .orElse(ResponseEntity.notFound().build());
    }
}


