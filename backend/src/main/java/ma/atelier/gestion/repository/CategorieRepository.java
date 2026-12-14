package ma.atelier.gestion.repository;

import ma.atelier.gestion.entity.Categorie;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CategorieRepository extends JpaRepository<Categorie, Long> {
}
