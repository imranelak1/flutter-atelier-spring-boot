package ma.atelier.gestion.controller;

import java.time.Instant;
import java.util.List;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import ma.atelier.gestion.entity.Commande;
import ma.atelier.gestion.repository.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/commandes")
@RequiredArgsConstructor
public class CommandeController {
    private final CommandeRepository commandes;
    private final ClientRepository clients;
    private final ProduitRepository produits;

    public record Saisie(@NotNull Long clientId, @NotEmpty List<@NotNull Long> produitIds) { }

    @GetMapping
    public List<Commande> getAll() {
        return commandes.findAll();
    }

    @PostMapping
    public Commande create(@Valid @RequestBody Saisie data) {
        var commande = new Commande();
        commande.setDate(Instant.now());
        commande.setClient(clients.findById(data.clientId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND)));
        var ids = data.produitIds().stream().distinct().toList();
        var selection = produits.findAllById(ids);
        if (selection.size() != ids.size()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }
        commande.setProduits(selection);
        return commandes.save(commande);
    }
}
