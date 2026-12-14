package ma.atelier.gestion.entity;

import jakarta.persistence.Entity;
import jakarta.validation.constraints.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Getter @Setter
public class Categorie extends Element {
    @NotBlank @Size(max = 100)
    private String nom;

    @Size(max = 255)
    private String description;
}
