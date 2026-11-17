package ma.uir.awd.web;

import ma.uir.awd.metier.BusinessException;

import java.nio.file.Files;
import javax.servlet.http.HttpServletResponse;

public class PhotoAction extends IdentifiedAction {
    @Override
    protected String run() throws Exception {
        var path = PhotoStorage.file(Services.VEHICLES.publicVehicle(id()).getPhotoUrl());
        if (!Files.isRegularFile(path)) throw new BusinessException("Photo introuvable.");
        response().setContentType(path.toString().endsWith(".png") ? "image/png" : "image/jpeg");
        response().setContentLengthLong(Files.size(path));
        if (!"HEAD".equals(request().getMethod())) Files.copy(path, response().getOutputStream());
        return NONE;
    }

    @Override
    protected String onError() throws Exception {
        response().sendError(HttpServletResponse.SC_NOT_FOUND);
        return NONE;
    }
}
