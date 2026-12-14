package ma.atelier.gestion.entity;

import jakarta.persistence.Entity;
import jakarta.validation.constraints.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Getter @Setter
public class Client extends Element {
    @NotBlank @Size(max = 100)
    private String nom;

    @NotBlank @Email @Size(max = 200)
    private String email;

    @NotBlank @Pattern(regexp = "[+]?(?=(?:[^0-9]*[0-9]){6})[0-9 ()-]{6,24}")
    private String telephone;
}
