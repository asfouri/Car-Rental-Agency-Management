package ma.uir.awd.web;

import ma.uir.awd.metier.BusinessException;
import org.apache.struts2.dispatcher.multipart.UploadedFile;
import javax.imageio.ImageIO;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Locale;
import java.util.UUID;

public final class PhotoStorage {
    private static final long MAX_BYTES = 2L * 1024 * 1024;

    private PhotoStorage() {}

    static Path file(String name) {
        if (name == null || !name.matches("[0-9a-f-]{36}\\.(jpg|png)")) {
            throw new BusinessException("Photo introuvable.");
        }
        String configured = System.getenv("AUTOLOC_UPLOAD_DIR");
        Path directory = configured == null || configured.isBlank()
                ? Path.of(System.getProperty("catalina.base", "."), "autoloc-uploads") : Path.of(configured);
        return directory.resolve(name);
    }

    public static String store(UploadedFile upload) throws IOException {
        if (upload.length() <= 0 || upload.length() > MAX_BYTES || !upload.isFile()) {
            throw new BusinessException("La photo doit peser moins de 2 Mo.");
        }
        try (var stream = ImageIO.createImageInputStream(Path.of(upload.getAbsolutePath()).toFile())) {
            if (stream == null) throw new BusinessException("Photo illisible.");
            var readers = ImageIO.getImageReaders(stream);
            if (!readers.hasNext()) throw new BusinessException("Utilisez une image JPG ou PNG.");
            var reader = readers.next();
            try {
                reader.setInput(stream);
                String format = reader.getFormatName().toLowerCase(Locale.ROOT);
                if (!format.equals("jpeg") && !format.equals("png")) {
                    throw new BusinessException("Utilisez une image JPG ou PNG.");
                }
                if ((long) reader.getWidth(0) * reader.getHeight(0) > 16_000_000) {
                    throw new BusinessException("Les dimensions de la photo sont trop grandes.");
                }
                String filename = UUID.randomUUID() + (format.equals("png") ? ".png" : ".jpg");
                Path target = file(filename);
                Files.createDirectories(target.getParent());
                try (var out = Files.newOutputStream(target, java.nio.file.StandardOpenOption.CREATE_NEW)) {
                    if (!ImageIO.write(reader.read(0), format, out)) throw new IOException("Image encoding failed");
                } catch (IOException | RuntimeException error) {
                    Files.deleteIfExists(target);
                    throw error;
                }
                return filename;
            } finally {
                reader.dispose();
            }
        }
    }

    public static void discard(String filename) throws IOException {
        if (filename != null) Files.deleteIfExists(file(filename));
    }
}
