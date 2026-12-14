package ma.atelier.gestion.controller;

import java.util.List;
import ma.atelier.gestion.entity.Produit;
import ma.atelier.gestion.repository.CategorieRepository;
import ma.atelier.gestion.repository.ProduitRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/produits")
public class ProduitController extends CrudController<Produit> {
    private final ProduitRepository produits;
    private final CategorieRepository categories;

    public ProduitController(ProduitRepository produits, CategorieRepository categories) {
        super(produits);
        this.produits = produits;
        this.categories = categories;
    }

    @GetMapping("/categorie/{id}")
    public List<Produit> parCategorie(@PathVariable Long id) {
        return produits.findByCategorieId(id);
    }

    @Override
    protected void resolveLinks(Produit produit) {
        if (produit.getCategorie() == null) return;
        Long id = produit.getCategorie().getId();
        if (id == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        produit.setCategorie(categories.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND)));
    }
}
