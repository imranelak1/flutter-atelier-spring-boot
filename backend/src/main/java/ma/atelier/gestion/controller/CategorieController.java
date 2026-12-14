package ma.atelier.gestion.controller;

import ma.atelier.gestion.entity.Categorie;
import ma.atelier.gestion.repository.CategorieRepository;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/categories")
public class CategorieController extends CrudController<Categorie> {
    public CategorieController(CategorieRepository repository) {
        super(repository);
    }
}
